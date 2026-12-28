CREATE OR REPLACE PROCEDURE add_message(p_user_id INT, p_chat_id INT, p_text TEXT)
LANGUAGE plpgsql AS $$
DECLARE
    v_message_id INT;
BEGIN
    INSERT INTO messages (message_id, text_content, is_edited, views_count, is_pinned)
    VALUES ((SELECT COALESCE(MAX(message_id), 0) + 1 FROM messages), p_text, FALSE, 0, FALSE)
    RETURNING message_id INTO v_message_id;

    INSERT INTO message_sendings (user_id, chat_id, message_id, sented_at, is_read)
    VALUES (p_user_id, p_chat_id, v_message_id, CURRENT_TIMESTAMP, FALSE);

    RAISE NOTICE 'Сообщение % добавлено', v_message_id;
END;
$$;