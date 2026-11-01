#!/bin/bash
# 判断某个目录所在分区的使用率等级。用法：bash disk_level.sh 目录
dir=${1:-/}                 # 没给参数时默认检查 /
use=$(df --output=pcent "$dir" | tail -1 | tr -d ' %')
if [ "$use" -ge 90 ]; then
    echo "$dir 已用 $use%：危险，马上清理！"
elif [ "$use" -ge 80 ]; then
    echo "$dir 已用 $use%：警告，注意清理"
else
    echo "$dir 已用 $use%：正常"
fi
