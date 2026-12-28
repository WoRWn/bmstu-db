CREATE OR REPLACE FUNCTION clr_user_message_count(p_user_id INT)
RETURNS BIGINT
LANGUAGE plpython3u
AS $$
    result = plpy.execute(
        f"SELECT COUNT(*) AS cnt FROM message_sendings WHERE user_id = {p_user_id}"
    )
    return result[0]['cnt']
$$;