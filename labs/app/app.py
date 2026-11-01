"""星火 AI 小组 · 评论情感分析小应用（随书示例，第 6～10 章使用）

运行：  python app.py                    （开发测试，默认监听 127.0.0.1:8000）
上线：  gunicorn -w 2 -b 127.0.0.1:8000 app:app   （第 7 章写成 systemd 服务）
环境变量：MODEL_PATH 指定词典模型文件，APP_LOG 指定日志文件。
本书只讲怎样在 Linux 上安装、运行和部署它，不讲 Python 语法。
"""
import json
import logging
import os
import time

from flask import Flask, jsonify, request

BASE = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.environ.get("MODEL_PATH", os.path.join(BASE, "model", "lexicon.json"))
APP_LOG = os.environ.get("APP_LOG", os.path.join(BASE, "app.log"))

log = logging.getLogger("xinghuo")
log.setLevel(logging.INFO)
_h = logging.FileHandler(APP_LOG, encoding="utf-8")
_h.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(message)s", "%Y-%m-%d %H:%M:%S"))
log.addHandler(_h)

with open(MODEL_PATH, encoding="utf-8") as f:
    MODEL = json.load(f)
log.info("服务启动，模型 %s（版本 %s），PID %d", MODEL_PATH, MODEL["version"], os.getpid())

app = Flask(__name__)
app.json.ensure_ascii = False

PAGE = """<!doctype html><html lang="zh"><head><meta charset="utf-8"><title>星火评论情感分析</title>
<style>body{font-family:sans-serif;max-width:640px;margin:40px auto;padding:0 16px}textarea{width:100%;height:90px}
button{padding:6px 18px;margin-top:8px}#r{font-size:20px;margin-top:16px}</style></head><body>
<h1>星火评论情感分析</h1><p>输入一句商品评论，判断是好评还是差评。</p>
<textarea id="t">这款耳机音质很好，佩戴也舒服</textarea><br><button onclick="go()">分析</button><div id="r"></div>
<p style="color:#888;font-size:12px">模型版本 {version} · 主机 {host}</p>
<script>async function go(){const r=await fetch('/api/predict',{method:'POST',headers:{'Content-Type':'application/json'},
body:JSON.stringify({text:document.getElementById('t').value})});const d=await r.json();
document.getElementById('r').textContent=d.label==='positive'?'好评 😊（得分 '+d.score+'）':'差评 😞（得分 '+d.score+'）';}</script>
</body></html>"""


def predict(text):
    """词典打分：好评词加分，差评词减分；遇到否定词“不、没”时把紧跟的词反转。"""
    score = 0
    for word, w in MODEL["words"].items():
        start = text.find(word)
        while start >= 0:
            neg = start > 0 and text[start - 1] in MODEL["negations"]
            score += -w if neg else w
            start = text.find(word, start + 1)
    return ("positive" if score >= MODEL["threshold"] else "negative"), score


@app.get("/")
def index():
    return PAGE.replace("{version}", MODEL["version"]).replace("{host}", os.uname().nodename)


@app.post("/api/predict")
def api_predict():
    data = request.get_json(silent=True) or {}
    text = str(data.get("text", ""))[:500]
    t0 = time.time()
    label, score = predict(text)
    log.info("predict len=%d label=%s score=%d cost=%.1fms", len(text), label, score, (time.time() - t0) * 1000)
    return jsonify({"text": text, "label": label, "score": score, "model": MODEL["version"]})


@app.get("/health")
def health():
    return jsonify({"status": "ok", "model": MODEL["version"], "pid": os.getpid()})


if __name__ == "__main__":
    app.run(host=os.environ.get("HOST", "127.0.0.1"), port=int(os.environ.get("PORT", "8000")))
