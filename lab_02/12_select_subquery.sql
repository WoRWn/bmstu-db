SELECT 'By messages' AS Criteria, u.username AS "Best User"
FROM users u
JOIN (
    SELECT ms.user_id, COUNT(*) AS msg_count
    FROM message_sendings ms
    GROUP BY ms.user_id
    ORDER BY msg_count DESC
    LIMIT 1
) AS top ON top.user_id = u.user_id

UNION

SELECT 'By views' AS Criteria, u.username AS "Best User"
FROM users u
JOIN (
    SELECT ms.user_id, SUM(m.views_count) AS total_views
    FROM message_sendings ms
    JOIN messages m ON m.message_id = ms.message_id
    GROUP BY ms.user_id
    ORDER BY total_views DESC
    LIMIT 1
) AS top ON top.user_id = u.user_id;