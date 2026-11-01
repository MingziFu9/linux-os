#!/bin/bash
# 批量开账号脚本（第 10 章实验 10-3）
# 从名单文件读取用户名，建账号、加入组、设初始密码并要求首次登录修改。
# 用法：sudo bash add_users.sh users.txt
# 名单文件每行一个用户名，# 开头的行和空行会跳过。

GROUP=ai-team                  # ← 可以改：加入的组
INIT_PASS='Xinghuo@2026'       # ← 改这里：初始密码

if [ "$(id -u)" -ne 0 ]; then
    echo "请用 sudo 运行：sudo bash $0 名单文件"
    exit 1
fi
if [ $# -ne 1 ] || [ ! -f "$1" ]; then
    echo "用法：sudo bash $0 名单文件"
    exit 1
fi

getent group "$GROUP" > /dev/null || groupadd "$GROUP"

count=0
while read -r name; do
    case "$name" in
        ""|\#*) continue ;;                 # 跳过空行和注释
    esac
    if id "$name" > /dev/null 2>&1; then
        echo "跳过：$name 已经存在"
        continue
    fi
    useradd -m -s /bin/bash -G "$GROUP" "$name"
    echo "$name:$INIT_PASS" | chpasswd
    chage -d 0 "$name"
    echo "已创建：$name"
    count=$((count + 1))
done < "$1"

echo "完成：新建 $count 个账号"
