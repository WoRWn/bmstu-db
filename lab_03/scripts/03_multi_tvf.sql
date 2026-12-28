CREATE OR REPLACE FUNCTION chat_stats(p_min_members INT)
RETURNS TABLE(chat_id INT, title VARCHAR, msg_count BIGINT, avg_views NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT c.chat_id, c.title, COUNT(ms.message_id) AS msg_count, COALESCE(AVG(m.views_count), 0) AS avg_views
    FROM chats c
    LEFT JOIN message_sendings ms ON ms.chat_id = c.chat_id
    LEFT JOIN messages m ON m.message_id = ms.message_id
    WHERE c.members_count >= p_min_members
    GROUP BY c.chat_id, c.title;
END;
$$ LANGUAGE plpgsql;