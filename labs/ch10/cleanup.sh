#!/bin/bash
# 进入临时目录，准备清理（演示：cd 失败后会发生什么）
cd ~/xinghuo/tmp_not_exist
echo "当前目录：$(pwd)，准备删除这里的所有文件……"
