CREATE OR REPLACE FUNCTION reply_tree(p_root_id INT)
RETURNS TABLE(message_id INT, reply_to_message_id INT, text_content TEXT, level INT) AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE tree AS (
        SELECT m.message_id, m.reply_to_message_id, m.text_content, 0 AS lvl
        FROM messages m
        WHERE m.message_id = p_root_id

        UNION ALL

        SELECT m.message_id, m.reply_to_message_id, m.text_content, t.lvl + 1
        FROM messages m
        JOIN tree t ON m.reply_to_message_id = t.message_id
    )
    SELECT * FROM tree ORDER BY lvl, message_id;
END;
$$ LANGUAGE plpgsql;