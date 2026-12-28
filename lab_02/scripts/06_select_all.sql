SELECT message_id, text_content, views_count
FROM messages
WHERE views_count > ALL (
    SELECT views_count
    FROM messages
    WHERE message_id IN (
        SELECT message_id FROM message_sendings WHERE chat_id = 1
    )
);