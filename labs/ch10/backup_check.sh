#!/bin/bash
# 检查今天的备份是否已经完成
file=/backup/data-$(date +%F).tar.gz
if [ -f "$file" ]; then
    echo "今天的备份已完成：$file"
else
    echo "警告：今天还没有备份！"
fi
