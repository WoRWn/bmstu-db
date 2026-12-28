SELECT DISTINCT u.user_id, u.username, u.email 
FROM users u
JOIN message_sendings ms ON ms.user_id = u.user_id
JOIN attachments a ON a.message_id = ms.message_id
WHERE a.file_type = 'torrent'
ORDER BY u.user_id
