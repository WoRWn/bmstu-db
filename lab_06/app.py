#!/usr/bin/env python3
import psycopg2


def connect():
    return psycopg2.connect(
        dbname="messenger_db",
        user="worwn",
        host="/var/run/postgresql"
    )


def show(cur):
    rows = cur.fetchall()
    if len(rows) == 0:
        print("пусто")
        return
    for row in rows:
        print(row)


def task1_scalar():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("SELECT COUNT(*) FROM users")
        show(cur)
        cur.close()


def task2_joins():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("""
            SELECT u.username, c.title, m.text_content, ms.sented_at
            FROM message_sendings ms
            JOIN users u ON u.user_id = ms.user_id
            JOIN chats c ON c.chat_id = ms.chat_id
            JOIN messages m ON m.message_id = ms.message_id
            ORDER BY ms.sented_at DESC
            LIMIT 10
        """)
        show(cur)
        cur.close()


def task3_cte_window():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("""
            WITH t AS (
                SELECT user_id, COUNT(*) AS cnt
                FROM message_sendings
                GROUP BY user_id
            )
            SELECT u.username, t.cnt, RANK() OVER (ORDER BY t.cnt DESC)
            FROM t
            JOIN users u ON u.user_id = t.user_id
            ORDER BY 3
            LIMIT 10
        """)
        show(cur)
        cur.close()


def task4_metadata():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("""
            SELECT table_name, column_name, data_type
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name IN ('users', 'chats', 'messages')
            ORDER BY table_name, ordinal_position
        """)
        show(cur)
        cur.close()


def task5_scalar_function():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("""
            SELECT user_id, username, user_message_count(user_id)
            FROM users
            ORDER BY 3 DESC
            LIMIT 10
        """)
        show(cur)
        cur.close()


def task6_table_function():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("SELECT * FROM chat_stats(100)")
        show(cur)
        cur.close()


def task7_procedure():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("CALL add_message(1, 1, 'Hello world')")
        conn.commit()
        cur.execute("SELECT message_id, text_content FROM messages ORDER BY message_id DESC LIMIT 3")
        show(cur)
        cur.close()


def task8_system_function():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("SELECT version(), current_database(), current_user, now()")
        show(cur)
        cur.close()


def task9_create_table():
    with connect() as conn:
        cur = conn.cursor()
        cur.execute("""
            CREATE TABLE IF NOT EXISTS message_comments (
                note_id SERIAL PRIMARY KEY,
                user_id INT,
                message_id INT,
                note_text TEXT
            )
        """)
        conn.commit()
        print("таблица message_comments создана")
        cur.close()

def table_exists(cur, name):
    cur.execute("""
        SELECT EXISTS (
            SELECT 1 FROM information_schema.tables
            WHERE table_schema = 'public' AND table_name = %s
        )
    """, (name,))
    return cur.fetchone()[0]


def task10_insert():
    with connect() as conn:
        cur = conn.cursor()
        if not table_exists(cur, "message_comments"):
            print("таблица message_comments не существует")
            cur.close()
            return
        cur.execute(
            "INSERT INTO message_comments (user_id, message_id, note_text) VALUES (%s, %s, %s)",
            (1, 1, "test comment")
        )
        conn.commit()
        cur.execute("SELECT * FROM message_comments ORDER BY note_id DESC LIMIT 5")
        show(cur)
        cur.close()


def task11_remove():
    with connect() as conn:
        cur = conn.cursor()
        if not table_exists(cur, "message_comments"):
            print("таблица message_comments не существует")
            cur.close()
            return
        cur.execute("DROP TABLE message_comments")
        conn.commit()
        print("таблица message_comments удалена")
        cur.close()
        
def task12_chat_settings():
    chat_id = input("введите chat_id: ").strip()
    with connect() as conn:
        cur = conn.cursor()

        cur.execute("""
            SELECT who_can_send, who_can_add_members
            FROM chat_settings
            WHERE chat_id = %s
        """, (chat_id,))
        print("настройки чата:")
        show(cur)

        cur.execute("""
            SELECT m.message_id, m.text_content, ms.user_id
            FROM message_sendings ms
            JOIN messages m ON m.message_id = ms.message_id
            WHERE ms.chat_id = %s
            ORDER BY ms.sented_at DESC
            LIMIT 5
        """, (chat_id,))
        print("последние 5 сообщений:")
        show(cur)

        cur.close()

def main():
    while True:
        print()
        print("1 - скалярный запрос")
        print("2 - JOIN")
        print("3 - CTE + окно")
        print("4 - метаданные")
        print("5 - скалярная функция")
        print("6 - табличная функция")
        print("7 - процедура")
        print("8 - системная функция")
        print("9 - создать таблицу")
        print("10 - вставить данные")
        print("11 - удалить таблицу message_comments")
        print("12 - настройки чата + последние 5 сообщений")
        print("0 - выход")

        c = input("выбор: ")

        if c == "0":
            break
        elif c == "1":
            task1_scalar()
        elif c == "2":
            task2_joins()
        elif c == "3":
            task3_cte_window()
        elif c == "4":
            task4_metadata()
        elif c == "5":
            task5_scalar_function()
        elif c == "6":
            task6_table_function()
        elif c == "7":
            task7_procedure()
        elif c == "8":
            task8_system_function()
        elif c == "9":
            task9_create_table()
        elif c == "10":
            task10_insert()
        elif c == "11":
            task11_remove()
        elif c == "12":
            task12_chat_settings()
        else:
            print("нет такого пункта")


if __name__ == "__main__":
    main()
