---
title: 常见问题
description: 按类别整理的常见问题，每个答案都链接回教材正文
---

# 常见问题

这里按类别整理了学习本课程时最常遇到的问题。点开问题查看简短的回答，想深入了解，就顺着链接回到正文对应的小节。命令报错的速查表见[附录 C 常见报错速查](../appendix/c-errors.md)。

## 课程与学习方法 { #faq-1 }

??? question "我只用过 Windows，学 Linux 难不难？"

    不难。本书从零开始，每条命令都给完整的示例和正常输出。关键是每天敲一敲：先在[网页模拟终端](../sims/terminal/index.md)里练，再在自己的 Ubuntu 上做一遍。详见[第 1 章](../chapters/01-intro/index.md)。

??? question "要不要背命令？"

    常用的二三十条命令用多了自然就记住了，不用死记硬背。记不住选项时会查帮助更重要（`--help`、`man`、`tldr`），见[第 2 章](../chapters/02-command-line/index.md)。闭卷考试的重点在每章的“考点”框里。

??? question "学 Ubuntu 还是 openEuler？考 HCIA-openEuler 怎么办？"

    本书以 Ubuntu 24.04 为主线，每章用“openEuler 怎么做”小框说明不同之处，大部分命令两者完全一样。想考 HCIA-openEuler 的同学，建议再装一个 openEuler，把小框里的命令都敲一遍，并对照[证书考点对照](../certificate.md)和[附录 F](../appendix/f-openeuler.md)复习。

## 实验环境与排错 { #faq-2 }

??? question "我的电脑装不了 WSL2 怎么办？"

    可以用 VirtualBox 虚拟机装 Ubuntu（[附录 B](../appendix/b-environment.md#b-3) 有详细步骤），也可以领一台云服务器的免费试用。实在不行，先用[网页模拟终端](../sims/terminal/index.md)完成第 2～5 章的练习。

??? question "设置密码时屏幕上什么都不显示，是不是键盘坏了？"

    不是。Linux 输入密码时不显示任何字符，连星号都没有，这是为了防止旁边的人看到密码长度。照常输入、按回车即可。见[实验 1-1](../chapters/01-intro/index.md#1-1)。

??? question "书上的输出和我的电脑不一样？"

    用户名、主机名、时间、内核版本号、文件大小这些因电脑而异，以你的为准；命令的格式和关键内容应该一样。书中注明“格式示意”的，是编者环境无法完全复现的界面（如 Windows 的安装提示）。

??? question "实验把系统弄坏了，怎么办？"

    虚拟机用实验前拍的快照一键恢复（[附录 B](../appendix/b-environment.md#b-3)）。WSL 可以平时用 `wsl --export` 备份，坏了用 `wsl --import` 恢复，最坏的情况 `wsl --unregister` 后重装。所以改重要配置文件前，先 `cp 文件 文件.bak` 备份，这是本书反复强调的习惯。

## 命令与文件 { #faq-3 }

??? question "`rm` 删掉的文件能从回收站找回来吗？"

    不能。命令行的 `rm` 直接删除，没有回收站。删除前用 `ls` 确认要删的是哪些文件，批量删除时加 `-i` 逐个确认，千万不要以 root 身份运行 `rm -rf` 加上不确定的路径。见[第 3 章 3.2.3](../chapters/03-files/index.md#323)。

??? question "绝对路径和相对路径分不清怎么办？"

    看开头：以 `/` 开头的是绝对路径，从根目录出发，在哪里用都一样；不以 `/` 开头的是相对路径，从当前目录出发。不确定时先 `pwd` 看自己在哪。可以在[路径导航动画](../sims/path-nav/index.md)里多练几次。见[第 2 章](../chapters/02-command-line/index.md)。

??? question "`>` 和 `>>` 有什么区别？为什么我的文件被清空了？"

    `>` 覆盖：先把文件清空再写入；`>>` 追加：写在文件末尾。往日志或重要文件里写内容一定用 `>>`。见[第 4 章 4.2.2](../chapters/04-text/index.md#422)。

??? question "vim 退不出来怎么办？"

    先按 ++esc++ 回到普通模式，再输入 `:q!` 回车（不保存退出），或 `:wq` 回车（保存退出）。屏幕底部显示 `-- INSERT --` 时说明还在插入模式。见[第 4 章 4.1.2](../chapters/04-text/index.md#412)和 [vim 模式切换动画](../sims/vim-modes/index.md)。

## 用户与权限 { #faq-4 }

??? question "为什么不能一直用 root？"

    root 能修改系统的任何文件，一条打错的命令就可能毁掉整个系统，而且没有任何提示。平时用普通用户，需要管理员权限时在单条命令前加 `sudo`，这样每一次“危险操作”都是有意识的，也会留下记录。见[第 5 章 5.6](../chapters/05-users/index.md#56)。

??? question "`chmod 777` 能解决权限问题，为什么不推荐？"

    777 让所有人都能读、写、执行，等于把门锁拆了：任何用户都能改掉、删掉或替换你的文件。遇到 `Permission denied`，应该先 `ls -l` 看缺的是哪一组的哪个权限，只补需要的那一个。见[第 5 章 5.4.3](../chapters/05-users/index.md#543)和[谁能打开这个文件动画](../sims/who-can/index.md)。

??? question "把用户加进组以后，为什么还是没有权限？"

    组成员关系在登录时读取。加组以后要退出重新登录（SSH 断开重连，WSL 关掉窗口重开），再用 `id` 确认。另外 `usermod -aG` 的 `-a` 不能漏，漏了会把用户从其他附加组里移除。见[第 5 章](../chapters/05-users/index.md#534)。

## 软件、进程与服务 { #faq-5 }

??? question "`apt` 和 `pip` 有什么区别？什么时候用哪个？"

    `apt` 装的是系统软件（如 nginx、tree、python3 本身），需要 sudo，所有用户共用；`pip` 装的是 Python 第三方库，应该装在项目自己的虚拟环境里，不加 sudo。在 Ubuntu 24.04 上直接对系统 Python 用 pip 会报 `externally-managed-environment`。见[第 6 章 6.5](../chapters/06-packages/index.md#65)。

??? question "关掉终端以后，正在跑的程序就停了，怎么让它继续跑？"

    临时任务用 `nohup 命令 > 日志 2>&1 &` 或 tmux；需要长期运行、开机自启的程序，写成 systemd 服务。见[第 7 章 7.4.3](../chapters/07-processes/index.md#743)、[7.5.4](../chapters/07-processes/index.md#754) 和 [7.9](../chapters/07-processes/index.md#79)。

??? question "`kill -9` 是不是最好用？"

    `kill -9` 强制结束，程序来不及保存数据、清理临时文件，可能留下损坏的文件。先用不带 `-9` 的 `kill`（发送 SIGTERM，请程序自己结束），等几秒还不退出再用 `-9`。服务要用 `systemctl stop`，不要直接 kill。见[第 7 章 7.4.1](../chapters/07-processes/index.md#741)。

??? question "命令在终端里能运行，放进 crontab 就不行？"

    cron 运行时的环境和你登录时不同：工作目录是家目录，`PATH` 只有几个系统目录，也没有激活虚拟环境。命令和文件全部写绝对路径，并把输出重定向到日志文件（`>> /home/xiaoxu/cron.log 2>&1`），就能看到报错。见[第 7 章 7.6.3](../chapters/07-processes/index.md#763)。

## 磁盘、网络与远程 { #faq-6 }

??? question "硬盘满了，先删什么？"

    先 `df -h` 看哪个分区满了，再用 `du -sh 目录/*` 一层层往下找大目录，用 `find -size +100M` 找大文件。日志、缓存、旧的模型检查点通常是大头。清空正在写的日志用 `> 文件名`，不要 `rm`。系统目录里的文件不认识就不要删。见[第 8 章 8.4](../chapters/08-storage/index.md#84)。

??? question "SSH 连不上服务器，从哪里开始查？"

    看报错：`Connection refused` 是服务器上 SSH 服务没运行或端口不对；`Connection timed out` 是被防火墙（或云安全组）挡住了，或者地址写错；`Permission denied (publickey)` 是密钥没配好。按[附录 C 的 C.9](../appendix/c-errors.md#c-9) 逐条对照。见[第 9 章 9.5](../chapters/09-network/index.md#95)。

??? question "开启 ufw 会不会把自己锁在服务器外面？"

    会，如果启用前没有放行 SSH。所以顺序一定是：先 `sudo ufw allow OpenSSH`，再 `sudo ufw enable`，并且保留当前窗口，另开一个窗口测试能否登录。云服务器还要在控制台的安全组里放行。见[第 9 章 9.7.1](../chapters/09-network/index.md#971)。

## Shell 脚本 { #faq-7 }

??? question "脚本写好了，运行时提示 `Permission denied`？"

    新建的脚本默认没有执行权限。用 `chmod +x 脚本` 加上执行权限后用 `./脚本` 运行，或者直接 `bash 脚本`。见[第 10 章 10.1.1](../chapters/10-shell-script/index.md#1011)。

??? question "AI 帮我写的脚本，可以直接运行吗？"

    不要直接运行，尤其是要用 sudo 运行、会删除文件的脚本。先读懂它会删除或修改什么、变量为空时会怎样，用 `shellcheck` 检查，再在测试环境里试。见[第 10 章 10.10](../chapters/10-shell-script/index.md#1010)。

## 考试与证书 { #faq-8 }

??? question "期末考试怎么考？怎样复习？"

    期末为闭卷考试，题型有单选、多选、判断、简答和实操（写命令或脚本）。复习时：① 看每章的“考点”框和小结的思维导图；② 做每章课后练习和[在线模拟卷](../mock-exam.md)；③ 用[附录 A](../appendix/a-commands.md) 把常用命令过一遍；④ 把实验中的关键命令再敲一次。

??? question "不考 HCIA-openEuler，紫色的证书框和 openEuler 小框要看吗？"

    期末考试以 Ubuntu 为主，openEuler 小框和证书框可以略读，知道“有哪些不同”即可。以后工作中遇到国产服务器操作系统时，回头查[附录 F](../appendix/f-openeuler.md)就行。
