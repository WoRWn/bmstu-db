CREATE OR REPLACE PROCEDURE clr_update_last_seen(p_user_id INT)
LANGUAGE plpython3u
AS $$
    plpy.execute(
        f"UPDATE users SET last_seen = CURRENT_TIMESTAMP WHERE user_id = {p_user_id}"
    )
$$;