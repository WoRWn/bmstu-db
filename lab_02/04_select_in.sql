SELECT message_id, user_id, chat_id, sented_at
FROM message_sendings
WHERE user_id IN (
    SELECT user_id FROM users WHERE username LIKE 'Ivan%'
)  
AND chat_id IN (
    SELECT chat_id FROM chats WHERE chat_type = 'group'
);