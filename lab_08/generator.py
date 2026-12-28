import json
import os
import time
import datetime

OUTPUT_DIR = "./nifi_input"
os.makedirs(OUTPUT_DIR, exist_ok=True)

current_id = 50000

def generate_batch():
    global current_id
    messages = []
    
    for i in range(5):
        messages.append({
            "message_id": current_id,
            "text_content": f"Авто-сообщение от {datetime.datetime.now().strftime('%H:%M:%S')}",
            "is_edited": False,
            "views_count": 0,
            "is_pinned": False,
            "reply_to_message_id": None
        })
        current_id += 1
    
    now = datetime.datetime.now().strftime("%Y-%m-%dT%H-%M-%S")
    filename = f"msg_{current_id}_messages_{now}.json"
    filepath = os.path.join(OUTPUT_DIR, filename)
    
    with open(filepath, 'w', encoding='utf-8') as f:
        json.dump(messages, f, ensure_ascii=False, indent=2)
    print(f"Создан файл: {filepath}")

if __name__ == "__main__":
    print("Генератор запущен. Создаем ID, начиная с 50 000...")
    while True:
        generate_batch()
        time.sleep(3)