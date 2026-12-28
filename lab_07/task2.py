import json
from datetime import datetime
from pathlib import Path

from database import db, User

JSON_FILE = Path(__file__).with_name("users.json")

def export_json():
    with db.connection_context():
        rows = list(User.select(
            User.user_id, User.username, User.email, User.bio, User.last_seen
        ).dicts())
    for row in rows:
        if row["last_seen"]:
            row["last_seen"] = row["last_seen"].isoformat()
    _save(rows)
    print("Данные сохранены в", JSON_FILE.name)

def _read():
    return json.loads(JSON_FILE.read_text(encoding="utf-8"))

def _save(rows):
    JSON_FILE.write_text(json.dumps(rows, ensure_ascii=False, indent=4), encoding="utf-8")

def read_json():
    for user in _read()[:5]:
        print(user)

def update_json():
    users = _read()
    if users:
        users[0]["bio"] = input("Новый bio для первого пользователя: ")
        _save(users)
        print("Запись обновлена.")
    else:
        print("Файл пуст.")

def add_json():
    users = _read()
    users.append({
        "user_id": max((u["user_id"] for u in users), default=0) + 1,
        "username": "new_user",
        "email": "new@mail.ru",
        "bio": "new",
        "last_seen": datetime.now().isoformat(),
    })
    _save(users)
    print("Запись добавлена.")
    