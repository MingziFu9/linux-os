#!/bin/bash
# 实验 8-1 数据：在 ~/xinghuo 下制造“磁盘被塞满”的现场（约 1.3 GB，做完实验请清理）
# 用法：bash make_bloat.sh
set -e
B=$HOME/xinghuo
mkdir -p $B/logs $B/checkpoints $B/cache/pip $B/data/raw $B/docs
cd $B
# 训练检查点：每轮一个，越存越多
for i in $(seq -w 1 12); do fallocate -l 60M checkpoints/epoch_$i.pt; done
# 被遗忘的调试日志
fallocate -l 420M logs/debug-dump.log
for i in 1 2 3; do fallocate -l 15M logs/app.log.$i; done
fallocate -l 3M logs/app.log
# 下载缓存和压缩包
fallocate -l 90M cache/pip/torch-cache.bin
fallocate -l 35M data/raw/reviews_full.zip
fallocate -l 18M data/raw/reviews_full.csv
# 修改时间：调试日志和旧检查点是很久以前的
touch -d "45 days ago" logs/debug-dump.log
for i in 1 2 3 4 5 6 7 8; do touch -d "$((40 - i)) days ago" checkpoints/epoch_0$i.pt; done
echo "现场已布置好：$(du -sh $B | cut -f1)。用 df、du、find 找出谁占了空间。"
