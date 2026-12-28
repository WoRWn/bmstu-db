SELECT metadata->'tags' AS tags
FROM message_metadata
WHERE message_id = 1;

SELECT
    metadata->>'device'   AS device,
    metadata->>'os'       AS os,
    metadata->>'location' AS location
FROM message_metadata
WHERE message_id = 1;

SELECT metadata ? 'location' AS has_location
FROM message_metadata
WHERE message_id = 1;

UPDATE message_metadata
SET metadata = metadata || '{"priority": "high"}'::JSONB
WHERE message_id = 1;

SELECT metadata
FROM message_metadata
WHERE message_id = 1;

SELECT message_id,
       jsonb_array_elements_text(metadata->'tags') AS tag
FROM message_metadata
WHERE message_id = 1;
