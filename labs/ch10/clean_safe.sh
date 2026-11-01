#!/bin/bash
# 清理旧检查点（审查、修改后的版本）
set -euo pipefail
CKPT_DIR=${1:?用法：bash clean_safe.sh 检查点目录}
if [ ! -d "$CKPT_DIR" ]; then
    echo "目录不存在：$CKPT_DIR"
    exit 1
fi
# 先只列出 30 天前的检查点，确认无误后再把 -print 改成 -delete
find "$CKPT_DIR" -name "*.pt" -mtime +30 -print
