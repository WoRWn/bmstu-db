WITH Numbered AS (
    SELECT user_id, username, email, bio, last_seen,
           ROW_NUMBER() OVER (
               PARTITION BY username, email, bio, last_seen
               ORDER BY user_id
           ) AS rn
    FROM users
)
DELETE FROM users
WHERE user_id IN (
    SELECT user_id FROM Numbered WHERE rn > 1
);