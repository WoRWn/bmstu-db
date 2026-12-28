SELECT u.user_id, u.username
FROM users u
WHERE u.user_id IN (
    SELECT ms.user_id
    FROM message_sendings ms
    GROUP BY ms.user_id
    HAVING COUNT(*) = (
        SELECT MAX(msg_count)
        FROM (
            SELECT COUNT(*) AS msg_count 
            FROM message_sendings
            GROUP BY user_id
        ) AS counts
    )
);