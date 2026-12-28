CREATE OR REPLACE FUNCTION clr_generate_message()
RETURNS INT
LANGUAGE plpython3u
AS $$
    from faker import Faker
    import random

    fake = Faker()

    text = fake.sentence(nb_words=6)
    is_edited = random.choice([True, False])
    views_count = random.randint(0, 10000)
    is_pinned = random.choice([True, False, False, False])

    max_id = plpy.execute("SELECT COALESCE(MAX(message_id), 0) AS mid FROM messages")[0]["mid"]
    new_id = max_id + 1

    plpy.execute(
        f"INSERT INTO messages "
        f"VALUES ({new_id}, '{text}', {is_edited}, {views_count}, {is_pinned}, NULL)"
    )

    return new_id
$$;
