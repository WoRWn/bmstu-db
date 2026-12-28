CREATE DATABASE messenger_db;

CREATE TABLE users (
    user_id INT,
    username VARCHAR(50),
    email VARCHAR(50),
    bio TEXT,
    last_seen TIMESTAMP
);

CREATE TABLE chats (
    chat_id INT,
    title VARCHAR(20),
    description TEXT,
    chat_type VARCHAR(20),
    members_count INT
);

CREATE TABLE messages (
    message_id INT,
    text_content TEXT,
    is_edited BOOLEAN,
    views_count INT,
    is_pinned BOOLEAN,
    reply_to_message_id INT
);

CREATE TABLE attachments (
    attachment_id INT,
    file_name VARCHAR(50),
    file_type VARCHAR(20),
    file_size BIGINT,
    storage_url TEXT,
    message_id INT
);

CREATE TABLE chat_settings (
    setting_id INT,
    chat_id INT,
    is_history_visible BOOLEAN,
    who_can_send VARCHAR(20),
    who_can_add_members VARCHAR(20)
);

CREATE TABLE message_sendings (
    user_id INT,
    chat_id INT,
    message_id INT,
    sented_at TIMESTAMP,
    is_read BOOLEAN
);