CREATE OR REPLACE PROCEDURE print_chat_report()
LANGUAGE plpgsql AS $$
DECLARE
    v_chat RECORD;
    v_msg_count BIGINT;
    cur_chats CURSOR FOR
        SELECT chat_id, title, chat_type
        FROM chats 
        ORDER BY chat_id;
BEGIN
    OPEN cur_chats;
    LOOP
        FETCH cur_chats INTO v_chat;
        EXIT WHEN NOT FOUND;

        SELECT COUNT(*) INTO v_msg_count
        FROM message_sendings
        WHERE chat_id = v_chat.chat_id;

        RAISE NOTICE 'Чат % (%) - сообщений: %', v_chat.chat_id, v_chat.title, v_msg_count;
    END LOOP;
    CLOSE cur_chats;
END;
$$;
