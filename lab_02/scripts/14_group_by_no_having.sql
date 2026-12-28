SELECT c.chat_id, c.title,
       COUNT(ms.message_id) AS MsgCount,
       AVG(m.views_count) AS AvgViews
FROM chats c
LEFT OUTER JOIN message_sendings ms ON ms.chat_id = c.chat_id
LEFT OUTER JOIN messages m ON m.message_id = ms.message_id
WHERE c.chat_type = 'group'
GROUP BY c.chat_id, c.title;