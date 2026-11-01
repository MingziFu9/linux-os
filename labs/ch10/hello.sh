#!/bin/bash
# 我的第一个脚本：打印问候和当前的系统信息
echo "你好，星火小组！"
echo "今天是 $(date +%F)，现在登录的是 $USER"
echo "这台服务器已经运行了：$(uptime -p)"
