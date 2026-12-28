BEGIN;

\copy users (user_id, username, email, bio, last_seen) FROM '/home/worwn/Projects/BMSTU/semester5/BD/lab_01/data/users.csv' DELIMITER ',' CSV HEADER;

\copy chats (chat_id, title, description, chat_type, members_count) FROM '/home/worwn/Projects/BMSTU/semester5/BD/lab_01/data/chats.csv' DELIMITER ',' CSV HEADER;

\copy messages (message_id, text_content, is_edited, views_count, is_pinned, reply_to_message_id) FROM '/home/worwn/Projects/BMSTU/semester5/BD/lab_01/data/messages.csv' DELIMITER ',' CSV HEADER;

\copy attachments (attachment_id, file_name, file_type, file_size, storage_url, message_id) FROM '/home/worwn/Projects/BMSTU/semester5/BD/lab_01/data/attachments.csv' DELIMITER ',' CSV HEADER;

\copy chat_settings (setting_id, chat_id, is_history_visible, who_can_send, who_can_add_members) FROM '/home/worwn/Projects/BMSTU/semester5/BD/lab_01/data/chat_settings.csv' DELIMITER ',' CSV HEADER;

\copy message_sendings (user_id, chat_id, message_id, sented_at, is_read) FROM '/home/worwn/Projects/BMSTU/semester5/BD/lab_01/data/message_sendings.csv' DELIMITER ',' CSV HEADER;

COMMIT;