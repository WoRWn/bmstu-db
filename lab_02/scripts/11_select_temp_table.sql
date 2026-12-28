CREATE TEMP TABLE TopSenders AS
SELECT ms.user_id, COUNT(*) AS msg_count
FROM message_sendings ms
WHERE ms.user_id IS NOT NULL
GROUP BY ms.user_id;