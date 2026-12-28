from peewee import fn

from database import db, User, Message, MessageSending

def select_users():
    with db.connection_context():
        print("Первые 5 пользователей:")
        for user in User.select().order_by(User.user_id).limit(5):
            print(user.user_id, user.username, user.email)

def select_messages():
    with db.connection_context():
        query = (MessageSending.select(
            User.username.alias("user"), 
            Message.text_content.alias("text"), 
            MessageSending.sented_at
        ).join(User).switch(MessageSending).join(Message).limit(5))
        
        for row in query.dicts():
            print(row)

def change_data():
    with db.connection_context():
        with db.atomic():
            uid = (User.select(fn.MAX(User.user_id)).scalar() or 0) + 1
            User.create(
                user_id=uid, username=f"test_{uid}", 
                email=f"test_{uid}@mail.ru", bio="test"
            )
            print("Добавлен:", uid)
            
            User.update(bio="updated").where(User.user_id == uid).execute()
            print("Изменен:", uid)
            
            User.delete().where(User.user_id == uid).execute()
            print("Удален:", uid)

def call_procedure():
    with db.connection_context():
        db.execute_sql("CALL add_message(%s, %s, %s)", (1, 1, "LINQ Test Message"))
        print("Хранимая процедура add_message вызвана.")
        