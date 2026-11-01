#!/bin/bash
# 星火服务器巡检脚本（第 10 章实验 10-1）
# 检查磁盘、内存、负载和关键服务，超过阈值时输出“警告”。
# 用法：bash check.sh
# 退出状态：0 表示一切正常，1 表示发现问题（方便 cron 或其他脚本判断）

DISK_LIMIT=80                  # ← 可以改：磁盘使用率超过多少（%）报警
MEM_LIMIT=300                  # ← 可以改：可用内存少于多少（MB）报警
SERVICES="ssh nginx xinghuo"   # ← 可以改：要检查的服务，用空格隔开
DIRS="/ /data /models"         # ← 可以改：要检查的目录（不存在的会跳过）

warn=0                         # 发现的问题个数

echo "===== 星火服务器巡检 $(date '+%F %T') ====="

# 1. 磁盘使用率
for dir in $DIRS; do
    if [ ! -d "$dir" ]; then
        continue
    fi
    use=$(df --output=pcent "$dir" | tail -1 | tr -d ' %')
    if [ "$use" -ge "$DISK_LIMIT" ]; then
        echo "[警告] 磁盘 $dir 已用 ${use}%，超过 ${DISK_LIMIT}%"
        warn=$((warn + 1))
    else
        echo "[正常] 磁盘 $dir 已用 ${use}%"
    fi
done

# 2. 可用内存
avail=$(free -m | awk '/^Mem:/ {print $7}')
if [ "$avail" -lt "$MEM_LIMIT" ]; then
    echo "[警告] 可用内存只剩 ${avail} MB"
    warn=$((warn + 1))
else
    echo "[正常] 可用内存 ${avail} MB"
fi

# 3. 负载：1 分钟平均负载的整数部分和 CPU 核心数比较
load=$(cut -d ' ' -f 1 /proc/loadavg)
cores=$(nproc)
if [ "${load%.*}" -ge "$cores" ]; then
    echo "[警告] 负载 $load，CPU 只有 $cores 核"
    warn=$((warn + 1))
else
    echo "[正常] 负载 $load（$cores 核）"
fi

# 4. 关键服务
for svc in $SERVICES; do
    if systemctl is-active --quiet "$svc"; then
        echo "[正常] 服务 $svc 正在运行"
    else
        echo "[警告] 服务 $svc 没有运行"
        warn=$((warn + 1))
    fi
done

# 5. 汇总
if [ "$warn" -eq 0 ]; then
    echo "巡检结果：一切正常"
    exit 0
else
    echo "巡检结果：发现 $warn 个问题，请处理！"
    exit 1
fi
