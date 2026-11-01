#!/bin/bash
# 星火小组数据备份脚本（第 7 章实验 7-3 使用，第 10 章会学习怎样写这样的脚本）
# 把 ~/xinghuo/data 打包到 /backup，文件名带日期；删除 7 天前的旧备份。
SRC_DIR=/home/xiaoxu/xinghuo        # ← 改这里：换成你的用户名
DEST=/backup
FILE=$DEST/data-$(date +%F).tar.gz

tar czf "$FILE" -C "$SRC_DIR" data
echo "$(date '+%F %T') 备份完成：$FILE（$(du -h "$FILE" | cut -f1)）"
find "$DEST" -name 'data-*.tar.gz' -mtime +7 -print -delete
