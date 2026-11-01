---
title: 附录 A 常用命令速查
description: 按章节整理全书用到的常用命令，每条给出作用和典型用法
---

# 附录 A 常用命令速查

本表按章节整理全书用到的常用命令。“典型用法”一栏可以直接照着敲（把文件名、用户名换成你自己的）。记不住选项时，用 `命令 --help`、`man 命令` 或 `tldr 命令` 查帮助。标有 sudo 的命令需要管理员权限。

!!! tip "怎样用这张表"
    考前复习：把“作用”一栏遮住，看命令说作用；再遮住“命令”一栏，看作用说命令。闭卷考试常考的命令，在正文的“考点”框里都有标注。

## A.1 认识系统（第 1、2 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `whoami` | 显示当前用户名 | `whoami` |
| `hostname` | 显示主机名 | `hostname` |
| `uname` | 显示内核信息 | `uname -r`（内核版本）、`uname -a`（全部） |
| `cat /etc/os-release` | 查看发行版名称和版本 | `cat /etc/os-release` |
| `lsb_release` | 查看 Ubuntu 版本 | `lsb_release -a` |
| `date` | 显示日期和时间 | `date` |
| `uptime` | 开机多久、平均负载 | `uptime` |
| `free` | 查看内存 | `free -h` |
| `lscpu` / `nproc` | 查看 CPU 信息、核心数 | `nproc` |
| `wsl`（Windows 中） | 管理 WSL | `wsl --install -d Ubuntu-24.04`、`wsl -l -v`、`wsl --shutdown` |

## A.2 命令行基础（第 2 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `pwd` | 显示当前所在目录 | `pwd` |
| `cd` | 切换目录 | `cd /var/log`、`cd ..`（上一级）、`cd ~` 或 `cd`（回家目录）、`cd -`（回上一个目录） |
| `ls` | 列出目录内容 | `ls -l`（详细）、`ls -a`（含隐藏文件）、`ls -lh`（大小带单位）、`ls -lt`（按时间） |
| `echo` | 输出文字或变量的值 | `echo $HOME` |
| `clear` | 清屏（或按 ++ctrl+l++） | `clear` |
| `history` | 查看命令历史 | `history`、`!25`（执行第 25 条）、`!!`（上一条） |
| `alias` / `unalias` | 定义、取消别名 | `alias ll='ls -alF'` |
| `type` | 查看命令是内置命令、别名还是程序 | `type cd` |
| `which` | 查看程序文件的位置 | `which python3` |
| `--help` | 命令的简要帮助 | `ls --help` |
| `man` | 查看手册（按 q 退出，/ 搜索） | `man ls`、`man 5 passwd` |
| `help` | 内置命令的帮助 | `help cd` |
| `tldr` | 常用例子速查 | `tldr tar` |
| `export` | 设置环境变量 | `export PATH=$PATH:~/bin` |
| `source` | 在当前 Shell 中执行文件，使配置立即生效 | `source ~/.bashrc` |

## A.3 文件与目录（第 3 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `mkdir` | 新建目录 | `mkdir -p xinghuo/data/raw`（自动建上级目录） |
| `touch` | 新建空文件或更新时间 | `touch notes.txt` |
| `cp` | 复制 | `cp a.txt b.txt`、`cp -r 目录 新目录`、`cp -i`（覆盖前询问） |
| `mv` | 移动或改名 | `mv a.txt docs/`、`mv old.txt new.txt` |
| `rm` | 删除（不进回收站） | `rm a.txt`、`rm -r 目录`、`rm -i`（逐个确认） |
| `rmdir` | 删除空目录 | `rmdir empty` |
| `tree` | 树状显示目录 | `tree -L 2 xinghuo` |
| `file` | 判断文件类型 | `file model.bin` |
| `stat` | 查看 inode、大小和时间 | `stat a.txt` |
| `ln` | 建链接 | `ln a.txt hard.txt`（硬链接）、`ln -s 目标 链接名`（软链接）、`ln -sfn`（改指向） |
| `find` | 按条件查找文件 | `find ~ -name "*.log"`、`find . -size +100M`、`find . -mtime -7`、`find . -type d` |
| `locate` | 按文件名快速查找（查数据库） | `locate nginx.conf`；先 `sudo updatedb` |
| `du` | 统计目录占用空间 | `du -sh *`、`du -h --max-depth=1` |
| `tar` | 打包、解包 | `tar -czvf b.tar.gz 目录`（打包压缩）、`tar -tzvf b.tar.gz`（查看）、`tar -xzvf b.tar.gz -C 目标目录`（解包） |
| `gzip` / `gunzip` | 压缩、解压单个文件 | `gzip big.csv`、`gunzip big.csv.gz` |
| `zip` / `unzip` | 与 Windows 通用的压缩包 | `zip -r a.zip 目录`、`unzip a.zip` |

## A.4 文本查看、编辑与处理（第 4 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `cat` | 显示整个文件 | `cat app.conf`、`cat -n`（带行号） |
| `less` | 分页查看（空格翻页，/ 搜索，q 退出） | `less access.log` |
| `head` / `tail` | 看开头、结尾几行 | `head -n 5 a.log`、`tail -n 20 a.log`、`tail -f a.log`（实时跟踪） |
| `wc` | 统计行数、单词数、字节数 | `wc -l access.log` |
| `vim` | 编辑文件 | `vim app.conf`：`i` 插入，++esc++ 回普通模式，`:wq` 保存退出，`:q!` 不保存退出 |
| `nano` | 简单的编辑器 | `nano notes.txt`（++ctrl+o++ 保存，++ctrl+x++ 退出） |
| `grep` | 按关键字或正则表达式筛选行 | `grep -n ERROR app.log`、`grep -i`（忽略大小写）、`grep -v "^#"`（排除）、`grep -r 关键字 目录`、`grep -c`（计数） |
| `sort` | 排序 | `sort -n`（按数字）、`sort -r`（倒序）、`sort -k2`（按第 2 列） |
| `uniq` | 去掉相邻的重复行 | `sort ips.txt` 之后接 `uniq -c`（计数） |
| `cut` | 取出指定列 | `cut -d: -f1 /etc/passwd` |
| `tr` | 替换或删除字符 | `tr a-z A-Z`、`tr -s " "`（压缩空格） |
| `sed` | 查找替换、删除行 | `sed "s/8000/8080/" app.conf`、`sed -i.bak ...`（改原文件并备份）、`sed "/^#/d"`（删注释行） |
| `awk` | 按列处理 | `awk '{print $1}' access.log`、`awk -F: '$3>=1000 {print $1}' /etc/passwd` |
| `diff` | 比较两个文件的不同 | `diff app.conf app.conf.bak` |
| `tee` | 同时输出到屏幕和文件 | `ls` 的结果交给 `tee list.txt` |
| `>`、`>>`、`<`、`2>`、`2>&1` | 重定向 | `ls > a.txt`（覆盖）、`>>`（追加）、`2>/dev/null`（丢掉报错）、`&> all.log`（全部写入） |

管道符（一条竖线）把前一个命令的输出交给后一个命令，例如统计访问最多的 IP：

```bash
awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -n 5
```

## A.5 用户、组与权限（第 5 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `id` | 查看用户的 UID、组 | `id`、`id xiaoli` |
| `sudo` | 以 root 身份执行一条命令 | `sudo apt update`、`sudo -i`（切换到 root）、`sudo -u xiaoli 命令` |
| `su` | 切换用户 | `su - xiaoli` |
| `useradd` | 新建用户（sudo） | `sudo useradd -m -s /bin/bash xiaoli` |
| `adduser` | 交互式新建用户（Ubuntu，sudo） | `sudo adduser xiaoli` |
| `passwd` | 设置密码 | `passwd`（改自己）、`sudo passwd xiaoli` |
| `usermod` | 修改用户（sudo） | `sudo usermod -aG ai-team xiaoli`（加入附加组，`-a` 不能少） |
| `userdel` | 删除用户（sudo） | `sudo userdel -r xiaoli`（连家目录一起删） |
| `groupadd` / `groupdel` | 新建、删除组（sudo） | `sudo groupadd ai-team` |
| `gpasswd` | 从组中移除用户 | `sudo gpasswd -d xiaoli ai-team` |
| `chmod` | 修改权限 | `chmod 755 run.sh`、`chmod u+x run.sh`、`chmod -R g+w 目录`、`chmod 2775 共享目录`（SGID） |
| `chown` | 修改属主、属组（sudo） | `sudo chown xiaoxu:ai-team 文件`、`sudo chown -R` |
| `chgrp` | 修改属组 | `sudo chgrp ai-team 文件` |
| `umask` | 查看、设置权限掩码 | `umask`、`umask 002` |
| `who` / `w` / `last` | 谁在登录、登录记录 | `w`、`last -n 5` |

## A.6 软件安装（第 6 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `apt update` | 更新软件包索引（sudo） | `sudo apt update` |
| `apt upgrade` | 升级已安装的软件（sudo） | `sudo apt upgrade` |
| `apt install` / `remove` / `purge` | 安装、卸载、连配置一起卸载（sudo） | `sudo apt install nginx`、`sudo apt purge nginx` |
| `apt search` / `show` | 搜索软件、查看详情 | `apt search htop`、`apt show tree` |
| `apt list --installed` | 列出已安装的软件 | `apt list --installed` |
| `apt autoremove` | 删除不再需要的依赖（sudo） | `sudo apt autoremove` |
| `dpkg` | 管理 .deb 文件 | `sudo dpkg -i x.deb`、`dpkg -l`、`dpkg -L tree`（列出包里的文件）、`dpkg -S /usr/bin/tree`（文件属于哪个包） |
| `python3 -m venv` | 建 Python 虚拟环境 | `python3 -m venv venv`，`source venv/bin/activate` 激活，`deactivate` 退出 |
| `pip` | 安装 Python 库（在虚拟环境中） | `pip install flask`、`pip install -r requirements.txt`、`pip list`、`pip freeze` |
| `snap` | 管理 snap 软件 | `snap list` |
| `dnf`（openEuler） | rpm 系的包管理 | 见[附录 F](f-openeuler.md) |

## A.7 进程、服务与定时任务（第 7 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `ps` | 查看进程 | `ps aux`、`ps -ef`、`ps aux --sort=-%cpu` 后接 `head` |
| `pgrep` | 按名字找进程 | `pgrep -a python3` |
| `top` / `htop` | 实时查看进程和资源（q 退出） | `top`，按 P 按 CPU 排序，按 M 按内存排序 |
| `kill` | 给进程发信号 | `kill 4448`（默认 SIGTERM）、`kill -9 4448`（强制）、`kill -l`（列出信号） |
| `pkill` / `killall` | 按名字结束进程 | `pkill -f train_sim.py` |
| `&`、`jobs`、`fg`、`bg` | 后台运行与作业管理 | `python3 train.py &`、++ctrl+z++ 暂停、`bg %1`、`fg %1` |
| `nohup` | 关掉终端后继续运行 | `nohup python3 train.py > train.log 2>&1 &` |
| `tmux` | 终端复用，断开后会话还在 | `tmux new -s train`，++ctrl+b++ 再按 d 分离，`tmux attach -t train` |
| `systemctl` | 管理服务 | `systemctl status nginx`、`sudo systemctl start/stop/restart/reload nginx`、`sudo systemctl enable --now xinghuo`、`sudo systemctl daemon-reload`、`systemctl is-active nginx` |
| `journalctl` | 查看 systemd 日志 | `journalctl -u xinghuo -n 20`、`journalctl -u nginx -f`、`journalctl -p err -b` |
| `crontab` | 编辑定时任务 | `crontab -e`、`crontab -l`；格式“分 时 日 月 周 命令”，如 `0 2 * * * /home/xiaoxu/backup.sh` |
| `systemd-analyze` | 分析开机耗时 | `systemd-analyze blame` |
| `reboot` / `shutdown` | 重启、关机（sudo） | `sudo reboot`、`sudo shutdown -h now`、`sudo shutdown -r +10` |

## A.8 磁盘与系统监控（第 8 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `df` | 查看各分区使用情况 | `df -h`、`df -i`（inode）、`df -hT`（带类型） |
| `du` | 查看目录大小 | `sudo du -sh /var/* 2>/dev/null` 后接 `sort -h` |
| `lsblk` | 列出磁盘和分区 | `lsblk`、`lsblk -f`（带文件系统和 UUID） |
| `fdisk` / `parted` | 分区（sudo） | `sudo fdisk -l`、`sudo parted /dev/sdb` |
| `mkfs` | 格式化（sudo） | `sudo mkfs.ext4 /dev/sdb1`、`sudo mkfs.xfs /dev/sdc1` |
| `mount` / `umount` | 挂载、卸载（sudo） | `sudo mount /dev/sdb1 /data`、`sudo umount /data`、`sudo mount -a`（测试 fstab） |
| `blkid` | 查看 UUID（sudo） | `sudo blkid /dev/sdb1` |
| `findmnt` | 查看挂载关系 | `findmnt /data`、`sudo findmnt --verify` |
| `pvcreate` / `vgcreate` / `lvcreate` | 建物理卷、卷组、逻辑卷（sudo） | `sudo lvcreate -n lv_models -L 5G vg_ai` |
| `pvs` / `vgs` / `lvs` | 查看 LVM | `sudo vgs` |
| `lvextend` | 扩容逻辑卷（sudo） | `sudo lvextend -r -L +3G /dev/vg_ai/lv_models` |
| `swapon` / `mkswap` | 交换空间（sudo） | `swapon --show`、`sudo mkswap /swapfile`、`sudo swapon /swapfile` |
| `vmstat` | CPU、内存、IO 概况 | `vmstat 2 5` |
| `iostat` | 磁盘读写情况（sysstat 包） | `iostat -x 2` |
| `lsof` | 查看文件被谁打开 | `sudo lsof /data`、`sudo lsof +L1`（已删除仍占用） |
| `dmesg` | 内核消息 | `sudo dmesg -T` 后接 `tail` |
| `logrotate` | 日志轮转 | `sudo logrotate -d /etc/logrotate.d/xinghuo`（试运行） |
| `nvidia-smi` | 查看 NVIDIA GPU | `nvidia-smi`、`watch -n 1 nvidia-smi` |

## A.9 网络与远程管理（第 9 章）

| 命令 | 作用 | 典型用法 |
|---|---|---|
| `ip` | 查看网卡、地址、路由 | `ip a`、`ip -br a`、`ip route` |
| `ping` | 测试能否到达 | `ping -c 4 www.ubuntu.com` |
| `resolvectl` | 查看 DNS、解析域名 | `resolvectl status`、`resolvectl query www.ubuntu.com` |
| `curl` | 访问网址 | `curl -I http://localhost`（只看响应头）、`curl -fs http://127.0.0.1:8000/health` |
| `wget` | 下载文件 | `wget 网址` |
| `ss` | 查看监听的端口 | `sudo ss -tlnp` |
| `hostnamectl` | 查看、修改主机名 | `sudo hostnamectl set-hostname xinghuo` |
| `netplan` | 配置网络（Ubuntu，sudo） | `sudo netplan try`（120 秒内不确认自动恢复）、`sudo netplan apply` |
| `ssh` | 远程登录 | `ssh xiaoxu@203.0.113.10`、`ssh -p 2222 ...`、`ssh xinghuo`（用 config 里的别名）、`ssh -L 8888:localhost:8888 xinghuo`（端口转发） |
| `ssh-keygen` | 生成密钥对 | `ssh-keygen -t ed25519`、`ssh-keygen -R 地址`（删除旧主机记录） |
| `ssh-copy-id` | 把公钥装到服务器 | `ssh-copy-id xiaoxu@203.0.113.10` |
| `sshd -T` | 查看 SSH 服务实际生效的配置（sudo） | `sudo sshd -T` 后接 `grep passwordauth` |
| `scp` | 远程复制 | `scp a.txt xinghuo:~/`、`scp -r 目录 xinghuo:~/` |
| `rsync` | 增量同步 | `rsync -avz 目录/ xinghuo:~/目录/`、`--delete`、`-n`（试运行） |
| `ufw` | 防火墙（Ubuntu，sudo） | `sudo ufw allow OpenSSH`、`sudo ufw allow 80/tcp`、`sudo ufw enable`、`sudo ufw status numbered`、`sudo ufw delete 3` |
| `nginx -t` | 检查 Nginx 配置（sudo） | `sudo nginx -t` 通过后再 `sudo systemctl reload nginx` |

## A.10 Shell 脚本（第 10 章）

| 写法 | 作用 | 例子 |
|---|---|---|
| `#!/bin/bash` | 第一行，指定解释器 | 写在脚本第一行 |
| `bash 脚本`、`./脚本` | 运行脚本（后者要先 `chmod +x`） | `bash check.sh` |
| `bash -x` / `bash -n` | 显示每一步执行、只检查语法 | `bash -x deploy.sh` |
| `变量=值`、`$变量`、`${变量}` | 定义和使用变量（等号两边不能有空格） | `name=xinghuo`、`echo "${name}_old"` |
| `$(命令)` | 命令替换 | `today=$(date +%F)` |
| `$(( ))` | 整数运算 | `echo $((3 + 5))` |
| `read` | 读入输入 | `read -p "请输入用户名：" user` |
| `$1`、`$#`、`$@`、`$0` | 位置参数 | `bash args.sh a b` |
| `$?` | 上一条命令的退出状态，0 为成功 | `echo $?` |
| `[ ]` | 条件测试（两边要有空格） | `[ -f 文件 ]`、`[ -d 目录 ]`、`[ "$a" = "$b" ]`、`[ $n -gt 80 ]` |
| `&&` 和两条竖线 | `&&`：前一条成功才执行后一条；两条竖线：前一条失败才执行后一条 | `mkdir -p /backup && echo 好了`；`ping -c1 xinghuo` 后接两条竖线和 `echo 不通` |
| `if … then … elif … else … fi` | 条件判断 | 见第 10.3 节 |
| `case … in … esac` | 多选一 | `case "$1" in start) …;; stop) …;; esac` |
| `for … in … do … done` | 遍历列表 | `for svc in ssh nginx cron; do systemctl is-active $svc; done` |
| `while … do … done` | 条件成立时循环 | `while read -r name group; do … done < users.txt` |
| `函数名() { … }` | 定义函数 | `log() { echo "[$(date +%T)] $1"; }` |
| `exit` | 结束脚本并返回状态 | `exit 1` |
| `set -euo pipefail` | 出错就停、变量未定义报错 | 写在重要脚本开头 |
| `shellcheck` | 检查脚本常见错误 | `shellcheck deploy.sh` |
