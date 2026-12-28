CREATE TABLE IF NOT EXISTS message_views_log (
    log_id SERIAL PRIMARY KEY,
    message_id INT,
    old_views INT,
    new_views INT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_views_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.views_count IS DISTINCT FROM NEW.views_count THEN
        INSERT INTO message_views_log (message_id, old_views, new_views)
        VALUES (NEW.message_id, OLD.views_count, NEW.views_count);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_views
AFTER UPDATE OF views_count ON messages
FOR EACH ROW
EXECUTE FUNCTION log_views_change();
