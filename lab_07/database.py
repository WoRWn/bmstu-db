import re
from urllib.parse import parse_qsl, unquote, urlparse
from peewee import (
    Model, PostgresqlDatabase, IntegerField, CharField, TextField, 
    DateTimeField, BooleanField, ForeignKeyField
)

db = PostgresqlDatabase(
    "messenger_db",
    user="worwn",
    password="",
    host="/var/run/postgresql" 
)

class BaseModel(Model):
    class Meta:
        database = db

class User(BaseModel):
    user_id = IntegerField(primary_key=True)
    username = CharField(max_length=50)
    email = CharField(max_length=50, constraints=[lambda value: re.match(r"^[a-zA-z0-9]+@[a-zA-z0-9]+\.[a-zA-z0-9]+$", value) is not None])
    bio = TextField(null=True)
    last_seen = DateTimeField(null=True)

    class Meta:
        table_name = "users"

class Chat(BaseModel):
    chat_id = IntegerField(primary_key=True)
    title = CharField(max_length=20)
    description = TextField(null=True)
    chat_type = CharField(max_length=20)
    members_count = IntegerField()

    class Meta:
        table_name = "chats"

class Message(BaseModel):
    message_id = IntegerField(primary_key=True)
    text_content = TextField(null=True)
    is_edited = BooleanField()
    views_count = IntegerField()
    is_pinned = BooleanField()
    reply_to_message_id = IntegerField(null=True)

    class Meta:
        table_name = "messages"

class MessageSending(BaseModel):
    user_id = ForeignKeyField(User, column_name="user_id")
    chat_id = ForeignKeyField(Chat, column_name="chat_id")
    message_id = ForeignKeyField(Message, column_name="message_id")
    sented_at = DateTimeField()
    is_read = BooleanField()

    class Meta:
        table_name = "message_sendings"
        primary_key = False
        