CREATE OR REPLACE FUNCTION clr_messages_by_period(p_date_from DATE, p_date_to DATE)
RETURNS TABLE(
    message_id INT, text_content TEXT, sented_at TIMESTAMP, has_attachment BOOLEAN
)
LANGUAGE plpython3u
AS $$
    result = plpy.execute(
        f"""
        SELECT m.message_id, m.text_content, ms.sented_at,
               EXISTS (
                   SELECT 1 FROM attachments a
                   WHERE a.message_id = m.message_id
               ) AS has_attachment
        FROM message_sendings ms
        JOIN messages m ON m.message_id = ms.message_id
        WHERE ms.sented_at >= '{p_date_from}' AND ms.sented_at < '{p_date_to}'::date
        ORDER BY ms.sented_at
        """
    )

    for row in result:
        yield (row['message_id'], row['text_content'], row['sented_at'],row['has_attachment'])
$$;
