#!/bin/bash
# 捣乱脚本（随书示例，第 8 章实验 8-3 使用）
# 在后台制造一种“系统变慢”的情况，让你用 top、free、df、iostat 找出原因。
#
#   bash hog.sh          随机制造一种问题，不告诉你是哪种（10 分钟后自动停止）
#   bash hog.sh cpu      两个进程把 CPU 吃满
#   bash hog.sh mem      一个进程占住约 1.5 GB 内存（内存小于 4 GB 的电脑会自动减少）
#   bash hog.sh disk     不停地往 ~/xinghuo/logs/debug-dump.log 写数据（约 2 GB），占磁盘读写和空间
#   bash hog.sh answer   公布答案
#   bash hog.sh stop     立即停止并清理
# 只影响当前用户，不需要 sudo。

MODE_FILE=/tmp/.hog_mode_$USER
DUMP=$HOME/xinghuo/logs/debug-dump.log
LIMIT=600   # 秒，到时自动停止

stop_all() {
    pkill -u "$USER" -f 'sha256sum /dev/zero' 2>/dev/null
    pkill -u "$USER" -f 'hog_mem_worker' 2>/dev/null
    pkill -u "$USER" -f "of=$DUMP" 2>/dev/null
    rm -f "$DUMP"
}

case "$1" in
  stop)   stop_all; rm -f "$MODE_FILE"; echo "已停止并清理。"; exit 0 ;;
  answer) if [ -f "$MODE_FILE" ]; then echo "答案：$(cat "$MODE_FILE")"; else echo "现在没有在捣乱。"; fi; exit 0 ;;
  cpu|mem|disk) MODE=$1; SHOW=yes ;;
  "")     MODES=(cpu mem disk); MODE=${MODES[$((RANDOM % 3))]}; SHOW=no ;;
  *)      echo "用法：bash hog.sh [cpu|mem|disk|answer|stop]"; exit 1 ;;
esac

stop_all
echo "$MODE" > "$MODE_FILE"
case "$MODE" in
  cpu)
    for i in 1 2; do timeout $LIMIT sha256sum /dev/zero >/dev/null 2>&1 & done ;;
  mem)
    total_mb=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
    size=1500; [ "$total_mb" -lt 4096 ] && size=$((total_mb / 3))
    timeout $LIMIT python3 -c "
import time  # hog_mem_worker
data = bytearray($size * 1024 * 1024)
for i in range(0, len(data), 4096):
    data[i] = 1
time.sleep($LIMIT)
" >/dev/null 2>&1 & ;;
  disk)
    mkdir -p "$(dirname "$DUMP")"
    ( timeout $LIMIT dd if=/dev/zero of="$DUMP" bs=1M count=2048 oflag=direct status=none; sleep $LIMIT; rm -f "$DUMP" ) >/dev/null 2>&1 & ;;
esac

if [ "$SHOW" = yes ]; then
  echo "已开始制造问题：$MODE（$LIMIT 秒后自动停止，提前停止用 bash hog.sh stop）"
else
  echo "系统开始变慢了……请用本章学的命令找出原因（$LIMIT 秒后自动停止）。"
  echo "查完后运行 bash hog.sh answer 看答案，bash hog.sh stop 停止。"
fi
