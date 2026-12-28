SELECT m.message_id, m.views_count,
        CASE
            WHEN m.views_count < 10 THEN 'Low'
            WHEN m.views_count < 100 THEN 'Medium'
            WHEN m.views_count < 1000 THEN 'High'
            ELSE 'Viral'
        END AS Popularity
FROM messages m;