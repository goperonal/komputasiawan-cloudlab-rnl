# pyrefly: ignore [missing-import]
from flask import Flask, request, render_template
import os
# pyrefly: ignore [missing-import]
import redis

app = Flask(__name__)
    
# Load configurations
app.config.from_pyfile('config_file.cfg')
button1 = app.config.get('VOTE1VALUE', 'Cats')
button2 = app.config.get('VOTE2VALUE', 'Dogs')
title = app.config.get('TITLE', 'Azure Voting App')

# Redis connection
redis_server = os.environ.get('REDIS', 'azure-vote-back')
redis_password = os.environ.get('REDIS_PWD', None)

def get_redis_client():
    try:
        if redis_password:
            client = redis.StrictRedis(host=redis_server, port=6379, password=redis_password, decode_responses=True)
        else:
            client = redis.StrictRedis(host=redis_server, port=6379, decode_responses=True)
        client.ping()
        return client
    except Exception as e:
        print(f"Redis connection error: {e}")
        return None

@app.route('/', methods=['GET', 'POST'])
def index():
    r = get_redis_client()
    if not r:
        return "<h3>Menghubungkan ke Redis backend... Silakan refresh halaman dalam beberapa detik.</h3>", 500

    if request.method == 'POST':
        action = request.form.get('vote')
        if action == 'reset':
            r.set(button1, 0)
            r.set(button2, 0)
        elif action in [button1, button2]:
            r.incr(action)

    # Init values if not present
    if r.get(button1) is None:
        r.set(button1, 0)
    if r.get(button2) is None:
        r.set(button2, 0)

    vote1 = int(r.get(button1) or 0)
    vote2 = int(r.get(button2) or 0)

    return render_template("index.html", value1=vote1, value2=vote2, button1=button1, button2=button2, title=title)

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=80)
