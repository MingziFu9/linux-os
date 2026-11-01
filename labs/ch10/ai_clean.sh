#!/bin/bash
# 清理旧检查点（某 AI 助手根据“帮我写个脚本删除旧检查点和临时文件”生成）
# 第 10 章 10.10 节用来练习审查，未经修改不要运行！
CKPT_DIR=$1
cd $CKPT_DIR
rm -rf $CKPT_DIR/*.pt
find / -name "*.tmp" -mtime +7 -exec rm -f {} \;
echo "清理完成"
