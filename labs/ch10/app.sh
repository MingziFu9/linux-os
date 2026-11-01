#!/bin/bash
# 星火应用管理小工具。用法：bash app.sh start|stop|restart|status
case "$1" in
    start|stop|restart)
        sudo systemctl "$1" xinghuo
        echo "已执行 $1，当前状态：$(systemctl is-active xinghuo)"
        ;;
    status)
        systemctl status xinghuo --no-pager | head -3
        ;;
    *)
        echo "用法：bash $0 start|stop|restart|status"
        exit 1
        ;;
esac
