CREATE OR REPLACE PROCEDURE delete_reply_tree(p_root_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    WITH RECURSIVE tree AS (
        SELECT message_id FROM messages WHERE message_id = p_root_id
        UNION ALL
        SELECT m.message_id
        FROM messages m
        JOIN tree t ON m.reply_to_message_id = t.message_id
    )
    DELETE FROM messages 
    WHERE message_id IN (SELECT message_id FROM tree);

    RAISE NOTICE 'Дерево ответов от % удалено', p_root_id;
END;
$$;