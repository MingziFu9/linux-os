# 星火评论情感分析小应用

随书示例应用，第 6 章装环境、第 7 章做成服务、第 9 章用 Nginx 发布、第 10 章一键部署。

```bash
python3 -m venv ~/xinghuo/venv
source ~/xinghuo/venv/bin/activate
pip install -r requirements.txt
python app.py              # 浏览器打开 http://127.0.0.1:8000
```

文件：`app.py` 应用程序；`model/lexicon.json` 词典“模型”；`requirements.txt` 依赖清单；`train_sim.py` 模拟训练脚本（第 7 章）；`hog.sh` 捣乱脚本（第 8 章）。
