SELECT u.user_id, u.username,
       (SELECT AVG(m.views_count)
        FROM messages m
        JOIN message_sendings ms ON ms.message_id = m.message_id
        WHERE ms.user_id = u.user_id) AS AvgViews,
        (SELECT MAX(m.views_count)
         FROM messages m
         JOIN message_sendings ms ON ms.message_id = m.message_id
         WHERE ms.user_id = u.user_id) AS MaxViews
FROM users u;