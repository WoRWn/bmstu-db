WITH UserMsgCounts (user_id, msg_count) AS (
    SELECT user_id, COUNT(*) AS total
    FROM message_sendings
    WHERE user_id IS NOT NULL
    GROUP BY user_id
)
SELECT AVG(msg_count) AS "Avg message count for user"
FROM UserMsgCounts;