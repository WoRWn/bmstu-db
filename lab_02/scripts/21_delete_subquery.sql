DELETE FROM users
WHERE user_id IN (
    SELECT u.user_id
    FROM users u
    LEFT OUTER JOIN message_sendings ms ON ms.user_id = u.user_id
    WHERE ms.user_id IS NULL
      AND u.username LIKE 'test%'
);