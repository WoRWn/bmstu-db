WITH RECURSIVE ReplyTree (message_id, reply_to_message_id, text_content, Level) AS (
    SELECT m.message_id, m.reply_to_message_id, m.text_content, 0 AS Level
    FROM messages m
    WHERE m.reply_to_message_id IS NULL

    UNION ALL

    SELECT m.message_id, m.reply_to_message_id, m.text_content, rt.Level + 1
    FROM messages m
    JOIN ReplyTree rt ON m.reply_to_message_id = rt.message_id
)
SELECT * FROM ReplyTree ORDER BY Level, message_id;