#!/bin/bash
# 实验 2-1 目录寻宝：在家目录下生成寻宝用的目录和文件
# 用法：bash make_treasure.sh      （重新运行会先删除旧的 ~/xunbao 再重建）
set -e
cd ~
rm -rf xunbao
mkdir -p xunbao/linshi xunbao/xinghuo/projects/.hidden/2026/11
printf '欢迎来到目录寻宝！\n第一条线索：宝藏在 xinghuo 目录下面某个地方。\n先 cd xinghuo，再用 ls 看看有什么。\n' > xunbao/寻宝说明.txt
printf '这里没有宝藏，回到上一级看看别的目录。\n' > xunbao/linshi/a.txt
printf '不错！宝藏在 projects 里。注意：有的目录名以点开头，要用 ls -a 才看得见。\n' > xunbao/xinghuo/线索2.txt
printf '这里只有说明文件。试试 ls -a。\n' > xunbao/xinghuo/projects/readme.txt
printf '就在这一层！用 ls -l 看看哪个文件最大。\n' > xunbao/xinghuo/projects/.hidden/2026/11/线索3.txt
printf '恭喜你找到宝藏！\n用 pwd 记下它的绝对路径，填进实验记录表。\n宝藏口令：XINGHUO-2026\n' > xunbao/xinghuo/projects/.hidden/2026/11/baozang.txt
printf '%.0s★' {1..60} >> xunbao/xinghuo/projects/.hidden/2026/11/baozang.txt
echo >> xunbao/xinghuo/projects/.hidden/2026/11/baozang.txt
: > xunbao/xinghuo/projects/.hidden/2026/11/kong.txt
echo "寻宝目录已生成：~/xunbao  先运行 cd ~/xunbao 和 cat 寻宝说明.txt 开始"
