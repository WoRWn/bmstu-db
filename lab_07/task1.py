from database import db, User, Message, MessageSending

def load_data():
    with db.connection_context():
        return list(User.select()), list(Message.select()), list(MessageSending.select())

def q1(users):
    print("Пользователи с bio:")
    print([u.username for u in users if u.bio is not None])

def q2(users):
    print("Сортировка по username:")
    print([u.username for u in sorted(users, key=lambda u: u.username)])

def q3(users):
    print("Вывод (username, email) для первых 10 пользователей:")
    print([{"user": u.username, "mail": u.email} for u in users[:10]])

def q4(users):
    print("Группировка по типу email:")
    groups = {}
    for u in users:
        domain = u.email.split('@')[-1] if '@' in u.email else 'unknown'
        
        if domain not in groups:
            groups[domain] = 0
        
        groups[domain] += 1
    print(groups)

def q5(users, messages, sendings):
    print("Вывод пользователей и их сообщений (первые 5):")
    
    result = []
    for s in sendings:
        s_user_id = s.user_id.user_id 
        s_message_id = s.message_id.message_id
        
        for u in users:
            if u.user_id == s_user_id:
                for m in messages:
                    if m.message_id == s_message_id:
                        result.append((u.username, m.text_content))
                        break
                break

    if not result:
        print("Совпадений не найдено.")
        return
    
    for row in result[:5]:
        print(f"{row[0]}: {row[1]}")
