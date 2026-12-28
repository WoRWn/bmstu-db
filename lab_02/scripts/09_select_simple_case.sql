SELECT m.message_id, ms.sented_at,
       CASE EXTRACT(YEAR FROM ms.sented_at)
            WHEN EXTRACT(YEAR FROM CURRENT_DATE) THEN 'This Year'
            WHEN EXTRACT(YEAR FROM CURRENT_DATE) - 1 THEN 'Last Year'
            ELSE 'Long ago'
        END AS "When"
FROM messages m
JOIN message_sendings ms ON ms.message_id = m.message_id;