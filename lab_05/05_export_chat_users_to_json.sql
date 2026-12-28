CREATE OR REPLACE VIEW v_chats_users_json AS
SELECT JSON_AGG(chat_data ORDER BY chat_id) AS data
FROM (
    SELECT
        c.chat_id,
        c.title,
        JSON_AGG(
            JSON_BUILD_OBJECT(
                'user_id',   u.user_id,
                'username',  u.username,
                'email',     u.email,
                'has_attachment', sub.has_attachment
            )
            ORDER BY u.user_id
        ) AS users
    FROM chats c
    JOIN (
        SELECT
            ms.chat_id,
            ms.user_id,
            EXISTS (
                SELECT 1
                FROM message_sendings ms2
                JOIN attachments a ON a.message_id = ms2.message_id
                WHERE ms2.chat_id = ms.chat_id
                  AND ms2.user_id = ms.user_id
            ) AS has_attachment
        FROM message_sendings ms
    ) AS sub ON sub.chat_id = c.chat_id
    JOIN users u ON u.user_id = sub.user_id
    WHERE c.chat_id <= 3
    GROUP BY c.chat_id, c.title
) AS chat_data;

\copy (SELECT data FROM v_chats_users_json) TO '/tmp/chats_users.json'
