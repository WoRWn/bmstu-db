CREATE OR REPLACE FUNCTION user_message_count(p_user_id INT)
RETURNS BIGINT AS $$
DECLARE
    v_count BIGINT;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM message_sendings 
    WHERE user_id = p_user_id;
    RETURN COALESCE(v_count, 0);
END;
$$ LANGUAGE plpgsql;