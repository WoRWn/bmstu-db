SELECT m.message_id, m.text_content
FROM messages m
WHERE NOT EXISTS (
    SELECT 1
    FROM attachments a
    WHERE a.message_id = m.message_id
);