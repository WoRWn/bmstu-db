CREATE OR REPLACE FUNCTION clr_string_accum(state TEXT, value TEXT)
RETURNS TEXT
LANGUAGE plpython3u
AS $$
    if value is None:
        return state
    if state is None:
        return value
    return state + ', ' + value
$$;

CREATE OR REPLACE FUNCTION clr_string_agg_final(state TEXT)
RETURNS TEXT
LANGUAGE plpython3u
AS $$
    return state
$$;

CREATE OR REPLACE AGGREGATE clr_string_agg(TEXT) (
    SFUNC = clr_string_accum,
    STYPE = TEXT,
    FINALFUNC = clr_string_agg_final
);
