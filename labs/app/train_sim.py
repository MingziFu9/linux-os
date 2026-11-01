"""模拟训练脚本（随书示例，第 7 章使用）

假装在训练一个情感分析模型：每轮打印一行 loss 和 acc，并真的让 CPU 忙一会儿，
这样在 ps、top 里能看到它占用 CPU。不需要安装任何第三方库，系统自带的 python3 就能运行。

用法：python3 train_sim.py [轮数] [每轮秒数]     默认 20 轮、每轮 3 秒
收到 Ctrl+C（SIGINT）或 kill（SIGTERM）时，会先“保存检查点”再退出；kill -9 则来不及保存。
"""
import math
import os
import random
import signal
import sys
import time

EPOCHS = int(sys.argv[1]) if len(sys.argv) > 1 else 20
SECONDS = float(sys.argv[2]) if len(sys.argv) > 2 else 3
CKPT = "checkpoint.txt"
random.seed(2026)
current = 0


def save_and_exit(signum, frame):
    name = signal.Signals(signum).name
    with open(CKPT, "w", encoding="utf-8") as f:
        f.write(f"epoch={current}\n")
    print(f"收到信号 {name}，已保存检查点 {CKPT}（第 {current} 轮），退出。", flush=True)
    sys.exit(0)


signal.signal(signal.SIGTERM, save_and_exit)
signal.signal(signal.SIGINT, save_and_exit)

print(f"开始训练：共 {EPOCHS} 轮，PID {os.getpid()}", flush=True)
for epoch in range(1, EPOCHS + 1):
    current = epoch
    end = time.time() + SECONDS
    x = 0.0
    while time.time() < end:  # 让 CPU 忙起来，模拟计算
        for i in range(20000):
            x += math.sqrt(i)
    loss = 0.69 * math.exp(-epoch / 6) + 0.05 + random.uniform(0, 0.02)
    acc = 1 - loss * 0.6 + random.uniform(-0.01, 0.01)
    print(f"epoch {epoch:2d}/{EPOCHS}  loss={loss:.4f}  acc={acc:.4f}", flush=True)
print("训练完成", flush=True)
