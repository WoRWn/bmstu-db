CREATE OR REPLACE FUNCTION user_messages(p_user_id INT)
RETURNS TABLE(message_id INT, text_content TEXT, sented_at TIMESTAMP) AS $$
    SELECT m.message_id, m.text_content, ms.sented_at
    FROM message_sendings ms
    JOIN messages m ON m.message_id = ms.message_id
    WHERE ms.user_id = p_user_id;
$$ LANGUAGE sql;