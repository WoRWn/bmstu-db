CREATE OR REPLACE FUNCTION messages_by_period(p_date_form DATE, p_date_to DATE)
RETURNS TABLE(message_id INT, text_content TEXT, sented_at TIMESTAMP, file_type VARCHAR) AS $$
    SELECT m.message_id, m.text_content, ms.sented_at, a.file_type
    FROM message_sendings ms
    JOIN messages m ON m.message_id = ms.message_id
    LEFT JOIN attachments a ON a.message_id = m.message_id
    WHERE ms.sented_at >= p_date_form AND ms.sented_at < (p_date_to)
    ORDER BY ms.sented_at;
$$ LANGUAGE sql;
