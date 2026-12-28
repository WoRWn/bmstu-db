CREATE SCHEMA IF NOT EXISTS lab4;

DO $$
BEGIN
    EXECUTE 'CREATE TYPE lab4.file_size_mb AS (
        size_value NUMERIC,
        unit TEXT
    )';
END
$$;
