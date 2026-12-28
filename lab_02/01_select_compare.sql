SELECT DISTINCT u1.last_seen, u1.username
FROM users u1
JOIN users AS u2 ON u2.last_seen = u1.last_seen
WHERE u2.user_id <> u1.user_id AND u1.username LIKE 'A%'
ORDER BY u1.last_seen, u1.username;