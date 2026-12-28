from task1 import load_data, q1, q2, q3, q4, q5
from task2 import export_json, read_json, update_json, add_json
from task3 import select_users, select_messages, change_data, call_procedure


def menu(title, items, actions, zero="Назад"):
    while True:
        print("\n" + title)
        for number, item in enumerate(items, 1):
            print(f"{number} - {item}")
        print("0 - " + zero)
        try:
            choice = int(input("Пункт: "))
        except ValueError:
            print("Введите число.")
            continue
        if choice == 0: return
        if not 1 <= choice <= len(actions):
            print("Нет такого пункта.")
            continue
        try:
            actions[choice - 1]()
        except Exception as error:
            print("Ошибка:", error)


def task1():
    users, messages, sendings = load_data() 
    menu("LINQ to Objects", [
        "Фильтр по заполненному bio",
        "Сортировка по username",
        "Вывод username и email",
        "Группировка по домену email",
        "Последние сообщения (по ID)",
    ], [
        lambda: q1(users), lambda: q2(users), lambda: q3(users),
        lambda: q4(users), lambda: q5(users, messages, sendings),
    ])


def task2():
    menu("LINQ to JSON", ["Выгрузить пользователей из БД в JSON", "Прочитать строки JSON",
         "Изменить био в JSON", "Добавить запись в JSON"],
         [export_json, read_json, update_json, add_json])


def task3():
    menu("LINQ to SQL", ["Запрос к одной таблице",
         "Запрос к нескольким таблицам (JOIN)", "Добавление/изменение/удаление",
         "Хранимая процедура add_message"],
         [select_users, select_messages, change_data, call_procedure])


def main():
    menu("Меню:",
         ["LINQ to Objects", "LINQ to JSON", "LINQ to SQL"],
         [task1, task2, task3], zero="Выход")


if __name__ == "__main__": main()
