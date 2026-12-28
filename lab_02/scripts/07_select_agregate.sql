SELECT AVG(views_count) AS "Actual AVG",
       SUM(views_count) / COUNT(message_id) as "Calc AVG"
FROM messages;