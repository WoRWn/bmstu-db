import psycopg2
import redis # type: ignore
import time
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import subprocess

DB_CONFIG = {
    "dbname": "messenger_db",
    "user": "worwn",
    "password": "12345", 
    "host": "localhost",
    "port": "5432"
}

SQL_QUERY = """
    SELECT m.text_content, COUNT(ms.message_id) + SUM(m.views_count) AS total_views
    FROM messages m
    JOIN message_sendings ms ON m.message_id = ms.message_id
    JOIN users u ON ms.user_id = u.user_id
    JOIN chats c ON ms.chat_id = c.chat_id
    GROUP BY m.text_content
    ORDER BY total_views DESC
    LIMIT 10;
"""

conn = psycopg2.connect(**DB_CONFIG) # type: ignore
cur = conn.cursor()
r = redis.Redis(host='localhost', port=6379, decode_responses=True)

def query_db():
    start = time.time()
    cur.execute(SQL_QUERY)
    cur.fetchall()
    conn.commit()
    return time.time() - start

def query_redis():
    start = time.time()
    data = r.get("top_messages")
    if data is None:
        cur.execute(SQL_QUERY)
        data = str(cur.fetchall())
        r.setex("top_messages", 60, data) 
    return time.time() - start

def run_experiment(scenario_name, duration=20):
    print(f"\nЗапуск сценария: {scenario_name}")
    times_db = []
    times_redis = []
    
    start_time = time.time()
    while time.time() - start_time < duration:
        t_db = query_db()
        t_redis = query_redis()
        
        times_db.append(t_db)
        times_redis.append(t_redis)
        
        print(f"  БД: {t_db*1000:.2f} мс | Redis: {t_redis*1000:.2f} мс", end="\r")
        time.sleep(2)
    
    print(f"\nСценарий '{scenario_name}' завершен.")
    
    plt.figure(figsize=(10, 5))
    plt.plot(times_db, label='PostgreSQL', marker='o', color='red')
    plt.plot(times_redis, label='Redis', marker='s', color='blue')
    plt.title(f'Сравнение времени запросов: {scenario_name}')
    plt.xlabel('Итерация')
    plt.ylabel('Время (секунды)')
    plt.legend()
    plt.grid(True)
    plt.tight_layout()
    
    filename = f"graph_{scenario_name}.png"
    plt.savefig(filename)
    plt.close()
    print(f"График сохранен: {filename}")

if __name__ == "__main__":
    r.flushdb() 

    run_experiment("1_static", duration=10)

    print("\nФоновый процесс добавления строк...")
    bg_insert = subprocess.Popen(['bash', '-c', 'while true; do sudo -u postgres psql -d messenger_db -c "INSERT INTO messages (message_id, text_content, views_count) VALUES (floor(random()*100000+30000), \'Новое\', 1);"; sleep 2; done'])
    run_experiment("2_insert", duration=15)
    bg_insert.terminate()

    r.flushdb()

    print("\nФоновый процесс удаления строк...")
    bg_delete = subprocess.Popen(['bash', '-c', 'while true; do sudo -u postgres psql -d messenger_db -c "DELETE FROM messages WHERE message_id > 30000;"; sleep 2; done'])
    run_experiment("3_delete", duration=15)
    bg_delete.terminate()

    r.flushdb()

    print("\nФоновый процесс изменения строк...")
    bg_update = subprocess.Popen(['bash', '-c', 'while true; do sudo -u postgres psql -d messenger_db -c "UPDATE messages SET views_count = views_count + 10 WHERE message_id = 1;"; sleep 2; done'])
    run_experiment("4_update", duration=15)
    bg_update.terminate()

    print("\nВсе графики построены и сохранены.")
    