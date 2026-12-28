SELECT ms.user_id, ms.message_id, m.views_count,
       AVG(m.views_count) OVER (PARTITION BY ms.user_id) AS AvgViews,
       MIN(m.views_count) OVER (PARTITION BY ms.user_id) AS MinViews,
       MAX(m.views_count) OVER (PARTITION BY ms.user_id) AS MaxViews
FROM message_sendings ms
JOIN messages m ON m.message_id = ms.message_id;