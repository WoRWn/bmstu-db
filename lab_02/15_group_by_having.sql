SELECT c.chat_id,
       AVG(m.views_count) AS "Average Views"
FROM chats c
JOIN message_sendings ms ON ms.chat_id = c.chat_id
JOIN messages m ON m.message_id = ms.message_id
GROUP BY c.chat_id
HAVING AVG(m.views_count) > (
    SELECT AVG(views_count) FROM messages
);