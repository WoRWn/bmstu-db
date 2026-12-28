import argparse
import getpass
import json
import os
import ssl
import time
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

class NiFi:
    def __init__(self, url, insecure):
        self.url = url.rstrip("/")
        self.token = os.getenv("NIFI_TOKEN", "")
        self.context = ssl.create_default_context()
        if insecure:
            self.context.check_hostname = False
            self.context.verify_mode = ssl.CERT_NONE

    def request(self, method, path, body=None, form=False):
        headers = {"Content-Type": "application/x-www-form-urlencoded" if form else "application/json"}
        if self.token:
            headers["Authorization"] = f"Bearer {self.token}"
        data = None if body is None else (urlencode(body) if form else json.dumps(body)).encode()
        request = Request(f"{self.url}/nifi-api/{path}", data=data, headers=headers, method=method)
        try:
            with urlopen(request, context=self.context, timeout=30) as response:
                result = response.read().decode()
        except HTTPError as error:
            raise RuntimeError(f"{method} {path}: HTTP {error.code}\n{error.read().decode()}") from error
        if not result: return None
        if form: return result.strip()
        return json.loads(result)  # type: ignore

    def login(self):
        if self.token or self.url.startswith("http://"): return
        self.token = self.request("POST", "access/token", {  # type: ignore
            "username": os.getenv("NIFI_USERNAME") or input("NiFi username: "),
            "password": os.getenv("NIFI_PASSWORD") or getpass.getpass("NiFi password: "),
        }, form=True)

    def create(self, parent, kind, component):
        return self.request("POST", f"process-groups/{parent}/{kind}", {  # type: ignore
            "revision": {"version": 0}, "component": component,
        })["id"]

    def configure(self, kind, identifier, properties, **settings):
        path = f"{kind}/{identifier}"
        entity = self.request("GET", path)  # type: ignore
        component = entity["component"]
        descriptors = component.get("config", component)["descriptors"]
        resolved = {}
        for label, value in properties.items():
            descriptor = next((item for item in descriptors.values()
                               if label in (item["name"], item.get("displayName"))), None)
            if descriptor is None:
                raise RuntimeError(f"{component['name']}: настройка {label!r} не найдена")
            for option in descriptor.get("allowableValues") or []:
                option = option["allowableValue"]
                if value in (option["value"], option.get("displayName")):
                    value = option["value"]
                    break
            resolved[descriptor["name"]] = value
        update = {"properties": resolved, **settings}
        body = {"id": identifier, **({"config": update} if kind == "processors" else update)}
        self.request("PUT", path, {"revision": entity["revision"], "component": body})

    def change_state(self, kind, identifier, state):
        path = f"{kind}/{identifier}"
        entity = self.request("GET", path)  # type: ignore
        self.request("PUT", f"{path}/run-status", {  # type: ignore
            "revision": entity["revision"], "state": state,
            "disconnectedNodeAcknowledged": False,
        })

    def wait_for(self, kind, identifier, field, value):
        deadline = time.monotonic() + 30
        while time.monotonic() < deadline:
            component = self.request("GET", f"{kind}/{identifier}")["component"]  # type: ignore
            if component.get(field) == value: return
            if component.get("validationStatus") == "INVALID":
                raise RuntimeError(f"{component['name']}: {component.get('validationErrors')}")
            time.sleep(0.5)
        raise RuntimeError(f"{component['name']}: ожидание {field}={value} превышено")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--url", default=os.getenv("NIFI_URL", "https://localhost:8443"))
    parser.add_argument("--group", default="ETL_Validation_Flow")
    parser.add_argument("--input-dir", default="/opt/nifi/nifi-current/nifi_input")
    parser.add_argument("--jdbc-driver", default="/opt/nifi/nifi-current/jdbc/postgresql-42.7.7.jar")
    parser.add_argument("--insecure", action="store_true")
    parser.add_argument("--start", action="store_true")
    args = parser.parse_args()

    schema = Path(__file__).with_name("json_schema.json").read_text(encoding="utf-8")
    api = NiFi(args.url, args.insecure)
    
    print("Ожидание запуска NiFi...")
    while True:
        try:
            api.login()
            break
        except Exception:
            time.sleep(5)

    root_flow = api.request("GET", "flow/process-groups/root")["processGroupFlow"]  # type: ignore
    if any(group["component"]["name"] == args.group for group in root_flow["flow"].get("processGroups", [])):
        raise RuntimeError(f"Группа {args.group!r} уже существует; задайте другое имя через --group")

    processor_types = api.request("GET", "flow/processor-types")["processorTypes"]  # type: ignore
    service_types = api.request("GET", "flow/controller-service-types")["controllerServiceTypes"]  # type: ignore

    group = api.create(root_flow["id"], "process-groups", {
        "name": args.group, "position": {"x": 100, "y": 100},
    })

    def create_component(kind, name, properties, x=0, y=0, label=None, **settings):
        types = processor_types if kind == "processors" else service_types
        extension = next(item for item in types if item["type"].rsplit(".", 1)[-1] == name)
        component = {"name": label or name, "type": extension["type"], "bundle": extension["bundle"]}
        if kind == "processors": component["position"] = {"x": x, "y": y}
        identifier = api.create(group, kind, component)
        api.configure(kind, identifier, properties, **settings)
        return identifier

    # Исправленные настройки сервисов (без жестких схем)
    reader = create_component("controller-services", "JsonTreeReader", {
        "Schema Access Strategy": "Infer Schema"
    })
    writer = create_component("controller-services", "JsonRecordSetWriter", {
        "Schema Write Strategy": "Do Not Write Schema",
        "Output Grouping": "Array"
    })
    
    host = os.getenv("DB_HOST", "172.17.0.1")
    port = os.getenv("DB_PORT", "5432")
    database = os.getenv("DB_NAME", "messenger_db")
    user = os.getenv("DB_USER", "worwn")
    
    pool = create_component("controller-services", "DBCPConnectionPool", {
        "Database Connection URL": f"jdbc:postgresql://{host}:{port}/{database}",
        "Database Driver Class Name": "org.postgresql.Driver",
        "Database Driver Locations": args.jdbc_driver,
        "Database User": user,
        "Password": os.getenv("DB_PASSWORD", "12345"),
    })

    processors = {}
    specifications = [
        ("get", "GetFile", {"Input Directory": args.input_dir, "File Filter": r".*\.json",
                            "Keep Source File": "false"}, 0, 0, []),
        ("convert", "ConvertRecord", {"Record Reader": reader, "Record Writer": writer}, 0, 160, []),
        ("validate", "ValidateJson", {"JSON Schema": schema, "JSON Schema Version": "Draft 2020-12"}, 0, 320, []),
        ("split", "SplitJson", {"JsonPath Expression": "$[*]"}, 0, 480, ["original"]),
        ("put", "PutDatabaseRecord", {"Record Reader": reader,
                                      "Database Connection Pooling Service": pool,
                                      "Database Type": "PostgreSQL", "Statement Type": "INSERT",
                                      "Schema Name": "public", "Table Name": "messages", 
                                      "Unmatched Column Behavior": "Ignore Unmatched Columns"}, 0, 640, []),
        # Заменили LogAttribute на стандартный, чтобы не было ошибок
        ("success", "LogAttribute", {}, 0, 800, ["success"]),
        ("error", "LogAttribute", {}, 500, 320, ["success"]),
    ]

    for key, name, properties, x, y, terminated in specifications:
        processors[key] = create_component("processors", name, properties, x, y,
                                           label=f"LogAttribute {key.upper()}" if name == "LogAttribute" else name,
                                           schedulingPeriod="1 sec", autoTerminatedRelationships=terminated)

    connections = [
        ("get", "convert", ["success"]),
        ("convert", "validate", ["success"]),
        ("convert", "error", ["failure"]),
        ("validate", "split", ["valid"]),
        ("validate", "error", ["invalid", "failure"]),
        ("split", "put", ["split"]),
        ("split", "error", ["failure"]),
        ("put", "success", ["success"]),
        ("put", "error", ["failure"]),
        ("put", "put", ["retry"]),
    ]

    for source, destination, relationships in connections:
        api.create(group, "connections", {
            "source": {"id": processors[source], "groupId": group, "type": "PROCESSOR"},
            "destination": {"id": processors[destination], "groupId": group, "type": "PROCESSOR"},
            "selectedRelationships": relationships,
            "backPressureObjectThreshold": 10000, "backPressureDataSizeThreshold": "1 GB",
        })

    for identifier in (reader, writer, pool):
        api.wait_for("controller-services", identifier, "validationStatus", "VALID")
        api.change_state("controller-services", identifier, "ENABLED")
        api.wait_for("controller-services", identifier, "state", "ENABLED")

    for identifier in processors.values():
        api.wait_for("processors", identifier, "validationStatus", "VALID")

    if args.start:
        for identifier in reversed(list(processors.values())):
            api.change_state("processors", identifier, "RUNNING")

    print(f"УСПЕХ! {args.group}: RUNNING")
    print(f"{api.url}/nifi/?processGroupId={group}")

if __name__ == "__main__":
    main()
    