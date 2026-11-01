#!/bin/bash
# 星火 AI 应用一键部署脚本（第 10 章综合项目，实验 10-2）
# 在一台全新的 Ubuntu 24.04 上完成第 5～9 章的全部配置：
#   账号与共享目录 → 软件 → 应用和 Python 环境 → systemd 服务 → Nginx → 防火墙 → 定时备份和巡检 → 验证
# 用法：把整个随书 labs 目录传到服务器，然后
#   cd labs/ch10/deploy && sudo bash deploy.sh
# 可以重复运行：已经做过的步骤会跳过。

set -euo pipefail              # 出错就停、变量没定义就停、管道中任何一步失败都算失败

# ---------- 配置（按需修改） ----------
APP_USER=${SUDO_USER:-xiaoxu}          # 运行应用的用户：默认是执行 sudo 的人
GROUP=ai-team
MEMBERS="xiaoli xiaozhou xiaochen"
INIT_PASS='Xinghuo@2026'               # ← 改这里：组员的初始密码
SHARE_DIR=/srv/ai-team/data
APP_HOME=/home/$APP_USER/xinghuo
LABS=$(cd "$(dirname "$0")/../.." && pwd)   # 随书 labs 目录的位置

# ---------- 工具函数 ----------
step=0
log() {
    step=$((step + 1))
    echo
    echo "==== 第 $step 步：$1 ===="
}
ok() {
    echo "  [完成] $1"
}
skip() {
    echo "  [跳过] $1"
}

# ---------- 检查 ----------
if [ "$(id -u)" -ne 0 ]; then
    echo "请用 sudo 运行：sudo bash $0"
    exit 1
fi
for f in "$LABS/app/app.py" "$LABS/ch07/xinghuo.service" "$LABS/ch07/backup.sh" "$LABS/ch09/xinghuo.nginx" "$LABS/ch10/check.sh"; do
    if [ ! -f "$f" ]; then
        echo "找不到 $f，请在随书 labs/ch10/deploy 目录里运行本脚本"
        exit 1
    fi
done
echo "开始部署：应用用户 $APP_USER，随书文件 $LABS"

# ---------- 1. 账号与共享目录（第 5 章） ----------
log "账号与共享目录"
if getent group "$GROUP" > /dev/null; then
    skip "组 $GROUP 已存在"
else
    groupadd "$GROUP"
    ok "建组 $GROUP"
fi
usermod -aG "$GROUP" "$APP_USER"
for u in $MEMBERS; do
    if id "$u" > /dev/null 2>&1; then
        skip "用户 $u 已存在"
    else
        useradd -m -s /bin/bash -G "$GROUP" "$u"
        echo "$u:$INIT_PASS" | chpasswd
        chage -d 0 "$u"
        ok "建用户 $u（首次登录要改密码）"
    fi
done
mkdir -p "$SHARE_DIR"
chown root:"$GROUP" "$SHARE_DIR"
chmod 2770 "$SHARE_DIR"
ok "共享目录 $SHARE_DIR（2770，组 $GROUP）"

# ---------- 2. 安装软件（第 6 章） ----------
log "安装 Nginx 和 Python 虚拟环境工具"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q > /dev/null
apt-get install -y -q nginx python3-venv curl > /dev/null
ok "nginx $(nginx -v 2>&1 | cut -d/ -f2)，$(python3 --version)"

# ---------- 3. 应用与 Python 环境（第 3、6 章） ----------
log "部署应用和 Python 环境"
sudo -u "$APP_USER" mkdir -p "$APP_HOME"/{app,data,logs}
cp -r "$LABS/app/." "$APP_HOME/app/"
chown -R "$APP_USER:$APP_USER" "$APP_HOME/app"
if [ -x "$APP_HOME/venv/bin/python" ]; then
    skip "虚拟环境已存在"
else
    sudo -u "$APP_USER" python3 -m venv "$APP_HOME/venv"
    ok "建虚拟环境 $APP_HOME/venv"
fi
sudo -u "$APP_USER" "$APP_HOME/venv/bin/pip" install -q -r "$APP_HOME/app/requirements.txt"
ok "安装依赖：$(tr '\n' ' ' < "$APP_HOME/app/requirements.txt")"

# ---------- 4. systemd 服务（第 7 章） ----------
log "把应用做成开机自启的服务"
sed "s#/home/xiaoxu#/home/$APP_USER#g; s#^User=.*#User=$APP_USER#" \
    "$LABS/ch07/xinghuo.service" > /etc/systemd/system/xinghuo.service
systemctl daemon-reload
systemctl enable --now xinghuo > /dev/null 2>&1
systemctl restart xinghuo
ok "xinghuo 服务：$(systemctl is-active xinghuo)，开机自启：$(systemctl is-enabled xinghuo)"

# ---------- 5. Nginx 反向代理（第 9 章） ----------
log "配置 Nginx 反向代理"
cp "$LABS/ch09/xinghuo.nginx" /etc/nginx/sites-available/xinghuo
ln -sf /etc/nginx/sites-available/xinghuo /etc/nginx/sites-enabled/xinghuo
rm -f /etc/nginx/sites-enabled/default
nginx -t 2> /dev/null
systemctl reload nginx
ok "Nginx 配置检查通过并已重新加载"

# ---------- 6. 防火墙（第 9 章） ----------
log "防火墙只放行 SSH 和网页"
ufw allow OpenSSH > /dev/null
ufw allow 80/tcp > /dev/null
ufw --force enable > /dev/null
ok "$(ufw status | head -1)，放行：$(ufw status | awk '/ALLOW/ && !/v6/ {print $1}' | tr '\n' ' ')"

# ---------- 7. 定时备份和巡检（第 7、10 章） ----------
log "设置定时备份和巡检"
mkdir -p /backup
chown "$APP_USER:$APP_USER" /backup
sed "s#/home/xiaoxu#/home/$APP_USER#g" "$LABS/ch07/backup.sh" > /usr/local/bin/xinghuo-backup
cp "$LABS/ch10/check.sh" /usr/local/bin/xinghuo-check
chmod 755 /usr/local/bin/xinghuo-backup /usr/local/bin/xinghuo-check
cat > /etc/cron.d/xinghuo <<CRON
# 星火 AI 应用的定时任务（由 deploy.sh 生成）
30 2 * * * $APP_USER /usr/local/bin/xinghuo-backup >> $APP_HOME/logs/backup.log 2>&1
0 * * * * $APP_USER /usr/local/bin/xinghuo-check >> $APP_HOME/logs/check.log 2>&1
CRON
ok "每天 2:30 备份，每小时整点巡检（/etc/cron.d/xinghuo）"

# ---------- 8. 验证 ----------
log "验证"
sleep 2
if curl -fs http://127.0.0.1/health > /dev/null; then
    ok "通过 Nginx 访问应用：$(curl -s http://127.0.0.1/health)"
else
    echo "  [失败] 通过 Nginx 访问不到应用，请检查：systemctl status xinghuo"
    exit 1
fi
/usr/local/bin/xinghuo-check || true

echo
echo "部署完成！在浏览器中打开 http://$(hostname -I | cut -d ' ' -f 1)/ 试试。"
