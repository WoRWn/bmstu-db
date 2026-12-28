INSERT INTO message_sendings (user_id, chat_id, message_id, sented_at, is_read)
SELECT u.user_id,
       1,
       (SELECT MAX(message_id) FROM messages),
       CURRENT_TIMESTAMP,
       FALSE
FROM users u
WHERE u.email LIKE '%@example.com';