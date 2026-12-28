DROP TABLE IF EXISTS message_metadata;
CREATE TABLE message_metadata (
    metadata_id SERIAL PRIMARY KEY,
    message_id INT,
    metadata JSONB
);

INSERT INTO message_metadata (message_id, metadata) VALUES
(1, '{"device": "iPhone 15", "os": "iOS 18", "location": "Moscow", "tags": ["work", "urgent"], "verified": true}'),
(2, '{"device": "Samsung S24", "os": "Android 15", "location": "SPb", "tags": ["personal"], "verified": false}'),
(3, '{"device": "MacBook Pro", "os": "macOS 15", "location": "Kazan", "tags": ["work"], "verified": true}'),
(4, '{"device": "Xiaomi 14", "os": "Android 14", "location": "Moscow", "tags": ["family", "photo"], "verified": false}'),
(5, '{"device": "iPad Air", "os": "iPadOS 18", "location": "Sochi", "tags": ["travel"], "verified": true}');

