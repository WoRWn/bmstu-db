CREATE OR REPLACE FUNCTION clr_after_sending_insert()
RETURNS TRIGGER
LANGUAGE plpython3u
AS $$
    chat_id = TD["new"]["chat_id"]
    plpy.execute(
        f"UPDATE chats SET members_count = members_count + 1 WHERE chat_id = {chat_id}"
    )
    return "OK"
$$;

CREATE TRIGGER trg_clr_after_sending
AFTER INSERT ON message_sendings
FOR EACH ROW
EXECUTE FUNCTION clr_after_sending_insert();
