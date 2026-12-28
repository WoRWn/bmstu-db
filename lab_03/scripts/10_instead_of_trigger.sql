CREATE OR REPLACE VIEW v_sendings_full AS
SELECT ms.user_id, u.username, ms.chat_id, c.title AS chat_title,
       ms.message_id, m.text_content, ms.sented_at, ms.is_read
FROM message_sendings ms
JOIN users u ON u.user_id = ms.user_id
JOIN chats c ON c.chat_id = ms.chat_id
JOIN messages m ON m.message_id = ms.message_id;

CREATE OR REPLACE FUNCTION v_sendings_insert()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO message_sendings (user_id, chat_id, message_id, sented_at, is_read)
    VALUES (NEW.user_id, NEW.chat_id, NEW.message_id, COALESCE(NEW.sented_at, CURRENT_TIMESTAMP), COALESCE(NEW.is_read, FALSE));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_v_sendings_insert
INSTEAD OF INSERT ON v_sendings_full
FOR EACH ROW
EXECUTE FUNCTION v_sendings_insert();
