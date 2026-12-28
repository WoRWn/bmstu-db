ALTER TABLE users ADD CONSTRAINT pk_users PRIMARY KEY (user_id);
ALTER TABLE users ALTER COLUMN username SET NOT NULL;
ALTER TABLE users ALTER COLUMN email SET NOT NULL;
ALTER TABLE users ADD CONSTRAINT uq_users_username UNIQUE (username);
ALTER TABLE users ADD CONSTRAINT uq_users_email UNIQUE (email);
ALTER TABLE users ADD CONSTRAINT valid_email CHECK (email LIKE '%@%.%');

ALTER TABLE chats ADD CONSTRAINT pk_chats PRIMARY KEY (chat_id);
ALTER TABLE chats ALTER COLUMN title SET NOT NULL;
ALTER TABLE chats ALTER COLUMN chat_type SET NOT NULL;
ALTER TABLE chats ALTER COLUMN members_count SET DEFAULT 1;
ALTER TABLE chats ADD CONSTRAINT ch_chat_type CHECK (chat_type IN ('private', 'group', 'channel'));
ALTER TABLE chats ADD CONSTRAINT ch_members_count CHECK (members_count >= 1);

ALTER TABLE messages ADD CONSTRAINT pk_messages PRIMARY KEY (message_id);
ALTER TABLE messages ALTER COLUMN views_count SET DEFAULT 0;
ALTER TABLE messages ALTER COLUMN is_edited SET DEFAULT FALSE;
ALTER TABLE messages ALTER COLUMN is_pinned SET DEFAULT FALSE;
ALTER TABLE messages ADD CONSTRAINT fk_msg_reply FOREIGN KEY (reply_to_message_id) REFERENCES messages(message_id) ON DELETE SET NULL; 

ALTER TABLE attachments ADD CONSTRAINT pk_attachments PRIMARY KEY (attachment_id);
ALTER TABLE attachments ALTER COLUMN file_name SET NOT NULL;
ALTER TABLE attachments ALTER COLUMN file_size SET NOT NULL;
ALTER TABLE attachments ALTER COLUMN message_id SET NOT NULL;
ALTER TABLE attachments ADD CONSTRAINT fk_att_msg FOREIGN KEY (message_id) REFERENCES messages(message_id) ON DELETE CASCADE;

ALTER TABLE chat_settings ADD CONSTRAINT pk_settings PRIMARY KEY (setting_id);
ALTER TABLE chat_settings ALTER COLUMN chat_id SET NOT NULL;
ALTER TABLE chat_settings ALTER COLUMN who_can_send SET DEFAULT 'all';
ALTER TABLE chat_settings ALTER COLUMN who_can_add_members SET DEFAULT 'all';
ALTER TABLE chat_settings ALTER COLUMN is_history_visible SET DEFAULT TRUE;
ALTER TABLE chat_settings ADD CONSTRAINT fk_set_chat FOREIGN KEY (chat_id) REFERENCES chats(chat_id) ON DELETE CASCADE;
ALTER TABLE chat_settings ADD CONSTRAINT ch_send CHECK (who_can_send IN ('all', 'admins_only'));
ALTER TABLE chat_settings ADD CONSTRAINT ch_add CHECK (who_can_add_members IN ('all', 'admins_only'));

ALTER TABLE message_sendings ADD CONSTRAINT pk_sendings PRIMARY KEY (user_id, chat_id, message_id);
ALTER TABLE message_sendings ALTER COLUMN sented_at SET NOT NULL;
ALTER TABLE message_sendings ALTER COLUMN is_read SET DEFAULT FALSE;
ALTER TABLE message_sendings ADD CONSTRAINT fk_send_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE; 
ALTER TABLE message_sendings ADD CONSTRAINT fk_send_chat FOREIGN KEY (chat_id) REFERENCES chats(chat_id) ON DELETE CASCADE;
ALTER TABLE message_sendings ADD CONSTRAINT fk_send_msg FOREIGN KEY (message_id) REFERENCES messages(message_id) ON DELETE CASCADE;