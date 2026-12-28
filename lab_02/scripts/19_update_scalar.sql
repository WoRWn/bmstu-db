UPDATE messages
SET views_count = (
    SELECT AVG(views_count) FROM messages
)
WHERE message_id = 5;