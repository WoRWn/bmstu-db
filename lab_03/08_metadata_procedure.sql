CREATE OR REPLACE PROCEDURE print_table_stats()
LANGUAGE plpgsql AS $$
DECLARE
    v_table RECORD;
    v_count BIGINT;
BEGIN
    FOR v_table IN
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
        ORDER BY table_name
    LOOP
        EXECUTE format('SELECT COUNT(*) FROM %I', v_table.table_name)
        INTO v_count;

        RAISE NOTICE 'Таблица % - строк: %', v_table.table_name, v_count;
    END LOOP;
END;
$$;
