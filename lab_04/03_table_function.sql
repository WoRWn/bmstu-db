CREATE OR REPLACE FUNCTION clr_user_messages(p_user_id INT)
RETURNS TABLE(message_id INT, text_content TEXT)
LANGUAGE plpython3u
AS $$
    result = plpy.execute(
        f"SELECT m.message_id, m.text_content "
        f"FROM message_sendings ms "
        f"JOIN messages m ON m.message_id = ms.message_id "
        f"WHERE ms.user_id = {p_user_id}"
    )
    for row in result:
        yield (row['message_id'], row['text_content'])
$$;
