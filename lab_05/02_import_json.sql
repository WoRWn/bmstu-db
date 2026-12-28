DROP TABLE IF EXISTS users_import;
CREATE TABLE users_import (
    user_id INT,
    username VARCHAR(50),
    email VARCHAR(50),
    bio TEXT,
    last_seen TIMESTAMP
);

INSERT INTO users_import (user_id, username, email, bio, last_seen)
SELECT
    (item->>'id')::INT,
    item->>'name',
    item->>'email',
    item->>'bio',
    (item->>'last_seen')::TIMESTAMP
FROM json_array_elements(
    (SELECT pg_read_file('/tmp/users.json')::JSON)
) AS item;
