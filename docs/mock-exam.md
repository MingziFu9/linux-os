---
title: 在线模拟卷
description: 按期末闭卷考试的题型和分值，从各章课后练习中组成的两套在线模拟卷，可以直接作答并查看解析
---

# 在线模拟卷

本课程期末为闭卷考试，重点是常用命令、基本概念和排错思路。下面两套模拟卷按期末考试的题型和分值，从各章课后练习中抽题组成，覆盖全书 10 章：

| 题型 | 题数 | 每题分值 | 合计 |
|---|---|---|---|
| 单项选择题 | 20 | 2 | 40 |
| 多项选择题 | 5 | 4 | 20 |
| 判断题 | 10 | 1 | 10 |
| 简答题 | 2 | 10 | 20 |
| 实操题 | 1 | 10 | 10 |

建议限时 90 分钟，先独立做完一整套，再展开“答案与解析”核对。简答题和实操题按参考答案的要点自评。实操题先在纸上写出命令或脚本，再到 Ubuntu 里运行验证。选择题和判断题可以直接点击作答；每道题解析下方的“回看”链接可以跳回对应章节复习。

## 模拟卷一

**一、单项选择题**（每题 2 分）

<div class="quiz" data-answer="C" markdown>

**1.** 下列关于操作系统的说法，正确的是（　　）。

- A. 操作系统是一种应用软件，和浏览器、微信地位相同
- B. 应用程序可以绕过操作系统直接控制硬件
- C. 操作系统负责管理硬件和程序，并为用户提供操作界面
- D. 只有带图形界面的才叫操作系统

</div>

??? tip "答案与解析"
    **答案：C**

    操作系统是系统软件，管硬件、管程序、给人用。A 错，它不是应用软件；B 错，应用程序要通过系统调用向内核申请使用硬件；D 错，服务器版 Linux 只有命令行界面，同样是操作系统。

    考查：操作系统的作用 · 认知层次：理解 · [回看 1.1.1](chapters/01-intro/index.md#111)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**2.** 在命令 `ls -l /etc` 中，`-l` 是（　　）。

- A. 命令名
- B. 选项
- C. 参数
- D. 路径

</div>

??? tip "答案与解析"
    **答案：B**

    命令格式是“命令名 [选项] [参数]”。`ls` 是命令名，以减号开头的 `-l` 是选项，`/etc` 是参数。

    考查：命令格式 · 认知层次：理解 · [回看 2.2.1](chapters/02-command-line/index.md#221)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**3.** Linux 系统中，存放系统和软件配置文件的目录是（　　）。

- A. `/var`
- B. `/etc`
- C. `/usr`
- D. `/opt`

</div>

??? tip "答案与解析"
    **答案：B**

    `/etc` 存放配置文件；`/var` 存放日志等变化的数据，`/usr` 存放系统软件，`/opt` 存放第三方软件。

    考查：FHS 目录用途 · 认知层次：记忆 · [回看 3.1.1](chapters/03-files/index.md#311)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**4.** 在 vim 中，从插入模式回到普通模式应按（　　）。

- A. `:`
- B. `i`
- C. ++esc++
- D. ++enter++

</div>

??? tip "答案与解析"
    **答案：C**

    ++esc++ 从任何模式回到普通模式。`i` 是从普通模式进入插入模式，`:` 是从普通模式进入命令行模式。

    考查：vim 模式切换 · 认知层次：记忆 · [回看 4.1.2](chapters/04-text/index.md#412)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**5.** Linux 中 root 用户的 UID 是（　　）。

- A. 0
- B. 1
- C. 1000
- D. 65535

</div>

??? tip "答案与解析"
    **答案：A**

    root 的 UID 是 0；系统用户一般是 1～999，普通用户从 1000 开始。

    考查：UID · 认知层次：记忆 · [回看 5.1](chapters/05-users/index.md#51)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**6.** 在 Ubuntu 中，只刷新软件包索引、不安装或升级任何软件的命令是（　　）。

- A. `sudo apt upgrade`
- B. `sudo apt update`
- C. `sudo apt install`
- D. `sudo apt refresh`

</div>

??? tip "答案与解析"
    **答案：B**

    `apt update` 从软件源下载最新的索引；`apt upgrade` 才真正升级已安装的软件。apt 没有 `refresh` 子命令。

    考查：apt update 与 upgrade · 认知层次：记忆 · [回看 6.3.1](chapters/06-packages/index.md#631)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**7.** Ubuntu 系统中 PID 为 1 的进程是（　　）。

- A. bash
- B. init.d
- C. systemd
- D. cron

</div>

??? tip "答案与解析"
    **答案：C**

    systemd 是内核启动的第一个进程，PID 为 1，是所有进程的根，负责启动和管理服务。

    考查：PID 1 · 认知层次：记忆 · [回看 7.1](chapters/07-processes/index.md#71)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**8.** `/dev/sdb2` 表示（　　）。

- A. 第 2 块硬盘的第 1 个分区
- B. 第 2 块硬盘的第 2 个分区
- C. 第 1 块硬盘的第 2 个分区
- D. 第 2 块 NVMe 固态硬盘

</div>

??? tip "答案与解析"
    **答案：B**

    sda、sdb 分别是第 1、2 块硬盘，后面的数字是分区编号。

    考查：设备命名 · 认知层次：记忆 · [回看 8.1.1](chapters/08-storage/index.md#811)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**9.** 在 `ip route` 的输出 `default via 10.0.2.2 dev ens4` 中，`10.0.2.2` 是（　　）。

- A. 本机的 IP 地址
- B. DNS 服务器
- C. 默认网关
- D. 子网掩码

</div>

??? tip "答案与解析"
    **答案：C**

    `default via` 后面是默认网关，发往其他网段的数据都交给它。本机地址用 `ip addr` 看，DNS 用 `resolvectl dns` 看。

    考查：默认路由 · 认知层次：理解 · [回看 9.1.3](chapters/09-network/index.md#913)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**10.** Shell 脚本第一行 `#!/bin/bash` 的作用是（　　）。

- A. 注释，没有任何作用
- B. 指定用 /bin/bash 解释执行这个脚本
- C. 给脚本加上执行权限
- D. 声明脚本的作者

</div>

??? tip "答案与解析"
    **答案：B**

    `#!` 开头的第一行叫 Shebang，用 `./脚本` 运行时，系统根据它找到解释器。它不能代替 `chmod +x`。

    考查：Shebang · 认知层次：记忆 · [回看 10.1.1](chapters/10-shell-script/index.md#1011)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**11.** Linux 内核最初是由（　　）编写的。

- A. 理查德·斯托曼
- B. 林纳斯·托瓦兹
- C. 丹尼斯·里奇
- D. 比尔·盖茨

</div>

??? tip "答案与解析"
    **答案：B**

    1991 年，芬兰大学生林纳斯·托瓦兹（Linus Torvalds）写出了 Linux 内核。斯托曼发起了 GNU 计划，里奇参与开发了 Unix 并发明了 C 语言。

    考查：Linux 的来历 · 认知层次：记忆 · [回看 1.2.3](chapters/01-intro/index.md#123)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**12.** 下列路径中，属于绝对路径的是（　　）。

- A. `log/nginx`
- B. `../www`
- C. `/var/log`
- D. `./a.txt`

</div>

??? tip "答案与解析"
    **答案：C**

    以 `/` 开头的是绝对路径。其他三个都从当前目录出发，是相对路径。

    考查：绝对路径与相对路径 · 认知层次：理解 · [回看 2.5.3](chapters/02-command-line/index.md#253)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**13.** 要一次建好多级目录 `a/b/c`（`a` 还不存在），应使用（　　）。

- A. `mkdir a/b/c`
- B. `mkdir -r a/b/c`
- C. `touch a/b/c`
- D. `mkdir -p a/b/c`

</div>

??? tip "答案与解析"
    **答案：D**

    `-p` 会把路径上缺少的上级目录一并建好。不加 `-p` 会报 `No such file or directory`；`mkdir` 没有 `-r` 选项；`touch` 建的是文件。

    考查：mkdir -p · 认知层次：应用 · [回看 3.2.1](chapters/03-files/index.md#321)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**14.** 在 vim 中修改了文件，想放弃修改直接退出，应输入（　　）。

- A. `:wq`
- B. `:q`
- C. `:w`
- D. `:q!`

</div>

??? tip "答案与解析"
    **答案：D**

    `:q!` 不保存强制退出。`:q` 在文件改过时会报 E37 拒绝退出。

    考查：vim 保存与退出 · 认知层次：应用 · [回看 4.1.3](chapters/04-text/index.md#413)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**15.** 保存用户加密后密码的文件是（　　）。

- A. `/etc/passwd`
- B. `/etc/group`
- C. `/etc/shadow`
- D. `/etc/sudoers`

</div>

??? tip "答案与解析"
    **答案：C**

    `/etc/passwd` 的密码字段只是一个 `x` 占位，加密的密码在只有 root 能读的 `/etc/shadow` 中。

    考查：用户配置文件 · 认知层次：记忆 · [回看 5.2.2](chapters/05-users/index.md#522)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**16.** openEuler 使用的软件包格式和上层包管理工具是（　　）。

- A. `.deb` 和 apt
- B. `.deb` 和 dnf
- C. `.rpm` 和 dnf
- D. `.rpm` 和 apt

</div>

??? tip "答案与解析"
    **答案：C**

    openEuler 属于 Red Hat 家族，用 `.rpm` 包，底层是 `rpm`，上层是 `dnf`（`yum` 是它的旧名，在 openEuler 上指向 dnf）。

    考查：软件包家族 · 认知层次：记忆 · [回看 6.1.2](chapters/06-packages/index.md#612)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**17.** `kill 1234` 默认向进程 1234 发送的信号是（　　）。

- A. SIGKILL（9）
- B. SIGTERM（15）
- C. SIGINT（2）
- D. SIGHUP（1）

</div>

??? tip "答案与解析"
    **答案：B**

    `kill` 不带参数时发送 SIGTERM，请求进程结束，程序可以先保存数据；`kill -9` 才发送 SIGKILL。

    考查：kill 与信号 · 认知层次：记忆 · [回看 7.4.1](chapters/07-processes/index.md#741)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**18.** 查看各分区使用率（已用、可用、Use%）的命令是（　　）。

- A. `du -sh`
- B. `lsblk`
- C. `df -h`
- D. `free -h`

</div>

??? tip "答案与解析"
    **答案：C**

    `df -h` 列出已挂载文件系统的大小和使用率；`du` 统计目录或文件占用的空间；`lsblk` 列出硬盘和分区的结构；`free` 看内存。

    考查：df 与 du · 认知层次：记忆 · [回看 8.1.3](chapters/08-storage/index.md#813)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**19.** SSH 服务默认使用的端口是（　　）。

- A. 21
- B. 22
- C. 80
- D. 443

</div>

??? tip "答案与解析"
    **答案：B**

    SSH 用 22，HTTP 网页用 80，HTTPS 用 443（21 是老的 FTP 文件传输服务）。

    考查：常用端口 · 认知层次：记忆 · [回看 9.1.1](chapters/09-network/index.md#911)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**20.** 下列变量赋值语句中，正确的是（　　）。

- A. `name = xiaoxu`
- B. `$name=xiaoxu`
- C. `name=xiaoxu`
- D. `name =xiaoxu`

</div>

??? tip "答案与解析"
    **答案：C**

    赋值时等号两边不能有空格，变量名前不加 `$`；取值时才加 `$`。

    考查：变量定义 · 认知层次：记忆 · [回看 10.2.1](chapters/10-shell-script/index.md#1021)
    { .quiz-meta }

**二、多项选择题**（每题 4 分）

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**1.** Linux 内核负责管理的有（　　）。

- A. 进程
- B. 内存
- C. 用户在网页上填写的表单内容
- D. 设备驱动和网络

</div>

??? tip "答案与解析"
    **答案：ABD**

    内核管进程、内存、文件系统、设备驱动和网络五件事。网页表单内容由浏览器和网站程序处理，不是内核的工作。

    考查：内核的功能 · 认知层次：理解 · [回看 1.3.2](chapters/01-intro/index.md#132)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**2.** 下列关于硬链接的说法，正确的有（　　）。

- A. 硬链接与原文件的 inode 号相同
- B. 创建硬链接后，`ls -l` 第 2 列的链接数会加 1
- C. 硬链接可以跨分区创建
- D. 删除原文件后，硬链接仍可以访问文件内容

</div>

??? tip "答案与解析"
    **答案：ABD**

    硬链接是同一个 inode 的另一个名字，只能在同一个分区（文件系统）内创建，也不能链接目录。

    考查：硬链接 · 认知层次：理解 · [回看 3.6.2](chapters/03-files/index.md#362)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**3.** 关于 `sudo useradd -m -s /bin/bash -G ai-team xiaoli`，下列说法正确的有（　　）。

- A. 会创建家目录 `/home/xiaoli`
- B. 登录 Shell 是 bash
- C. 主组是 ai-team
- D. ai-team 是 xiaoli 的附加组

</div>

??? tip "答案与解析"
    **答案：ABD**

    `-G` 指定附加组；主组由 `-g` 指定，不写时 Ubuntu 自动创建同名组 xiaoli 作为主组。

    考查：useradd 选项 · 认知层次：理解 · [回看 5.3.1](chapters/05-users/index.md#531)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**4.** 下列方法中，可以找到名为 train_sim.py 的 Python 进程 PID 的有（　　）。

- A. `pgrep -af train_sim`
- B. `ps aux | grep train_sim`
- C. `jobs -l`（在另一个终端中运行）
- D. `ps -ef | grep train_sim`

</div>

??? tip "答案与解析"
    **答案：ABD**

    `jobs` 只列出当前终端启动的作业，在别的终端里看不到。`pgrep -f` 匹配完整命令行，`-a` 显示命令。

    考查：查看进程 · 认知层次：应用 · [回看 7.2.1](chapters/07-processes/index.md#721)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**5.** 关于 SSH 密钥登录，下列说法正确的有（　　）。

- A. 公钥可以放到多台服务器上
- B. 私钥泄露后，应删除各服务器 `authorized_keys` 中对应的公钥
- C. 登录时私钥会通过网络加密后发送给服务器核对
- D. 公钥保存在服务器的 `~/.ssh/authorized_keys` 中

</div>

??? tip "答案与解析"
    **答案：ABD**

    登录时服务器出随机题，客户端用私钥签名后只发回签名，私钥从不在网络上传输，所以 C 错误。

    考查：密钥登录原理 · 认知层次：理解 · [回看 9.5.2](chapters/09-network/index.md#952)
    { .quiz-meta }

**三、判断题**（每题 1 分）

<div class="quiz quiz-judge" data-answer="√" markdown>

**1.** Android 手机的底层使用的是 Linux 内核。

</div>

??? tip "答案与解析"
    **答案：√**

    Android 基于 Linux 内核，在上面加了自己的程序框架和应用。

    考查：Linux 的应用领域 · 认知层次：记忆 · [回看 1.1.3](chapters/01-intro/index.md#113)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**2.** Linux 的命令不区分大小写，`LS` 和 `ls` 效果相同。

</div>

??? tip "答案与解析"
    **答案：×**

    Linux 的命令、选项和文件名都区分大小写，`LS` 会报 `command not found`。

    考查：区分大小写 · 认知层次：记忆 · [回看 2.2.3](chapters/02-command-line/index.md#223)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**3.** 在 Linux 命令行用 `rm` 删除的文件会先放进回收站，可以随时恢复。

</div>

??? tip "答案与解析"
    **答案：×**

    命令行的 `rm` 直接删除，不经过回收站，基本无法恢复。

    考查：rm 的风险 · 认知层次：记忆 · [回看 3.2.3](chapters/03-files/index.md#323)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**4.** `ls > wc` 的作用是把 `ls` 的结果交给 `wc` 命令统计行数。

</div>

??? tip "答案与解析"
    **答案：×**

    `>` 右边是文件名，这条命令会把 `ls` 的结果写进一个叫 `wc` 的文件。交给命令要用管道 `ls | wc -l`。

    考查：管道与重定向的区别 · 认知层次：理解 · [回看 4.3](chapters/04-text/index.md#43)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**5.** 能否删除一个文件，取决于这个文件本身有没有 w 权限。

</div>

??? tip "答案与解析"
    **答案：×**

    删除文件是修改目录的内容，看的是文件所在**目录**的 w（和 x）权限；目录设置了粘滞位时，还要求是文件的属主。

    考查：目录的 w 权限 · 认知层次：理解 · [回看 5.4.2](chapters/05-users/index.md#542)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**6.** `sudo apt install ./app.deb` 和 `sudo apt install app.deb` 效果相同。

</div>

??? tip "答案与解析"
    **答案：×**

    带 `./` 时 apt 把它当作本地文件安装；不带路径时会把 `app.deb` 当成软件源里的包名去找，报 `Unable to locate package`。

    考查：安装 .deb 文件 · 认知层次：应用 · [回看 6.3.6](chapters/06-packages/index.md#636)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**7.** `sudo systemctl start nginx` 之后，服务器重启时 nginx 一定会自动启动。

</div>

??? tip "答案与解析"
    **答案：×**

    `start` 只管现在；开机是否自动启动由 `enable` 决定。

    考查：start 与 enable · 认知层次：理解 · [回看 7.5.2](chapters/07-processes/index.md#752)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**8.** 卸载分区的命令是 `unmount`。

</div>

??? tip "答案与解析"
    **答案：×**

    是 `umount`，没有字母 n。

    考查：umount · 认知层次：记忆 · [回看 8.2.3](chapters/08-storage/index.md#823)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**9.** 第一次 SSH 连接服务器时出现指纹提示，说明服务器被黑客攻击了。

</div>

??? tip "答案与解析"
    **答案：×**

    第一次连接时本机还没有记录这台服务器的指纹，出现提示是正常的；以前连过、后来指纹变了，才会出现 `REMOTE HOST IDENTIFICATION HAS CHANGED` 警告，需要警惕。

    考查：主机指纹 · 认知层次：理解 · [回看 9.5.1](chapters/09-network/index.md#951)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**10.** 在 `[ ]` 中比较两个字符串是否相等，应该使用 `-eq`。

</div>

??? tip "答案与解析"
    **答案：×**

    `-eq` 用于比较整数；字符串相等用 `=`，不相等用 `!=`。

    考查：字符串比较 · 认知层次：记忆 · [回看 10.3.1](chapters/10-shell-script/index.md#1031)
    { .quiz-meta }

**四、简答题**（每题 10 分）

**1.** 文件 `report.md` 的 `ls -l` 显示为 `-rw-r----- 1 xiaoli ai-team 120 Nov 1 13:22 report.md`。请分别说明 xiaoli、ai-team 组的成员 xiaozhou、不在该组的 laoma 对这个文件能做什么（假设他们都能进入文件所在的目录）。

??? tip "答案与解析"
    **参考答案：** 权限为 640。xiaoli 是属主，对应 `rw-`，能读能改，不能执行；xiaozhou 不是属主但在 ai-team 组，对应 `r--`，只能读；laoma 既不是属主也不在组内，算其他人，对应 `---`，什么都不能做，`cat` 时报 `Permission denied`。

    考查：读懂权限 · 认知层次：分析 · [回看 5.4](chapters/05-users/index.md#54)
    { .quiz-meta }

**2.** 小周说：“我在服务器上用 `python3 -m http.server 8001` 开了服务，`ss` 也显示在监听，可宿舍的同学就是打不开。”请分析可能的原因，并写出排查和解决的命令。

??? tip "答案与解析"
    **参考答案：** ① 先在服务器上 `ss -tln | grep 8001` 看监听地址：如果是 `127.0.0.1:8001`，只有本机能访问，要去掉 `--bind 127.0.0.1` 或改成 `0.0.0.0`。② 如果监听的是 `0.0.0.0:8001`，再看防火墙：`sudo ufw status`，没有放行 8001 时外面的连接会被丢弃，同学那边表现为等很久后超时；临时放行 `sudo ufw allow 8001/tcp`，用完 `sudo ufw delete allow 8001/tcp`。③ 云服务器还要在控制台的安全组里放行 8001；学校机房的服务器要看出口设备是否映射了 8001（网络中心只映射了 22 和 80）。④ 在同学电脑上用 `curl -I http://服务器地址:8001` 验证。更好的做法是不开新端口，用 SSH 端口转发或通过 Nginx 发布。

    考查：端口与防火墙排查 · 认知层次：分析 · [回看 9.7.2](chapters/09-network/index.md#972)
    { .quiz-meta }

**五、实操题**（每题 10 分）

**1.** 编写脚本 `svc_check.sh`：接受任意多个服务名作为参数（如 `bash svc_check.sh ssh nginx cron`），逐个检查是否在运行，输出“服务名：运行中”或“服务名：未运行”；没有给参数时输出用法并以状态 1 退出；最后输出未运行的服务个数，有未运行的服务时以状态 1 退出。

??? tip "答案与解析"
    **参考做法：**

    ```bash
    #!/bin/bash
    # 检查服务是否在运行。用法：bash svc_check.sh 服务名……
    if [ $# -eq 0 ]; then
        echo "用法：bash $0 服务名……"
        exit 1
    fi
    down=0
    for svc in "$@"; do
        if systemctl is-active --quiet "$svc"; then
            echo "$svc：运行中"
        else
            echo "$svc：未运行"
            down=$((down + 1))
        fi
    done
    echo "未运行的服务：$down 个"
    [ "$down" -eq 0 ]
    ```

    `$#` 判断参数个数，`"$@"` 依次取出每个参数（加双引号保持每个参数完整）；最后一行 `[ "$down" -eq 0 ]` 的退出状态就是脚本的退出状态：全部运行时为 0，否则为 1。测试：`bash svc_check.sh ssh nginx nosuchsvc; echo $?`。

    考查：综合编程 · 认知层次：创造 · [回看 10.8](chapters/10-shell-script/index.md#108)
    { .quiz-meta }

## 模拟卷二

**一、单项选择题**（每题 2 分）

<div class="quiz" data-answer="A" markdown>

**1.** 下列发行版中，使用 `apt` 命令安装软件的是（　　）。

- A. Ubuntu
- B. openEuler
- C. Rocky Linux
- D. Fedora

</div>

??? tip "答案与解析"
    **答案：A**

    Ubuntu 属于 Debian 系，用 `.deb` 包和 `apt` 命令。openEuler、Rocky Linux、Fedora 使用 `.rpm` 包和 `dnf` 命令。

    考查：发行版的两大家族 · 认知层次：理解 · [回看 1.4.2](chapters/01-intro/index.md#142)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**2.** 运行 `pyhton3` 后显示 `Command 'pyhton3' not found`，最可能的原因是（　　）。

- A. 没有权限
- B. 文件不存在
- C. 选项写错了
- D. 命令名拼错了

</div>

??? tip "答案与解析"
    **答案：D**

    `command not found` 表示 bash 找不到这个命令。`pyhton3` 是 `python3` 的拼写错误，Ubuntu 还会提示 `did you mean: command 'python3'`。

    考查：看懂报错 · 认知层次：应用 · [回看 2.3.1](chapters/02-command-line/index.md#231)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**3.** 在 Linux 中给文件 `a.txt` 改名为 `b.txt`，应使用（　　）。

- A. `mv a.txt b.txt`
- B. `rename a.txt`
- C. `cp a.txt b.txt`
- D. `cd a.txt b.txt`

</div>

??? tip "答案与解析"
    **答案：A**

    Linux 用 `mv` 改名。`cp` 会保留原文件，得到两个文件。

    考查：mv 改名 · 认知层次：记忆 · [回看 3.3.2](chapters/03-files/index.md#332)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**4.** 在重定向中，数字 2 代表（　　）。

- A. 标准错误
- B. 标准输出
- C. 标准输入
- D. 第二个文件

</div>

??? tip "答案与解析"
    **答案：A**

    0 是标准输入，1 是标准输出，2 是标准错误。

    考查：三个数据通道 · 认知层次：记忆 · [回看 4.2.1](chapters/04-text/index.md#421)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**5.** 要把已有用户 xiaoxu 追加到 ai-team 组，同时保留他原来的附加组，正确的命令是（　　）。

- A. `sudo usermod -G ai-team xiaoxu`
- B. `sudo usermod -aG ai-team xiaoxu`
- C. `sudo useradd -G ai-team xiaoxu`
- D. `sudo groupadd ai-team xiaoxu`

</div>

??? tip "答案与解析"
    **答案：B**

    `-a` 表示追加。A 会用 ai-team 替换原有的全部附加组，可能让他失去 sudo 权限；C 是新建用户；D 是新建组。

    考查：usermod -aG · 认知层次：应用 · [回看 5.3.4](chapters/05-users/index.md#534)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**6.** 想知道 `/usr/bin/htop` 这个文件是哪个软件包安装的，应使用（　　）。

- A. `dpkg -l /usr/bin/htop`
- B. `dpkg -L /usr/bin/htop`
- C. `apt show /usr/bin/htop`
- D. `dpkg -S /usr/bin/htop`

</div>

??? tip "答案与解析"
    **答案：D**

    `dpkg -S 文件` 查文件属于哪个包；`dpkg -L 包名` 反过来，查一个包装了哪些文件；`dpkg -l` 列出已安装的包。openEuler 上对应 `rpm -qf`。

    考查：dpkg 查询 · 认知层次：应用 · [回看 6.3.5](chapters/06-packages/index.md#635)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**7.** 前台运行的程序被 `Ctrl+Z` 暂停后，要让它在后台继续运行，应使用（　　）。

- A. `bg`
- B. `fg`
- C. `jobs`
- D. `nohup`

</div>

??? tip "答案与解析"
    **答案：A**

    `bg` 让暂停的作业在后台继续；`fg` 调回前台；`jobs` 只是列出作业。

    考查：前台与后台 · 认知层次：应用 · [回看 7.3](chapters/07-processes/index.md#73)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**8.** `/etc/fstab` 中某行为 `UUID=c6f9…  /data  ext4  defaults,nofail  0  2`，其中 `/data` 表示（　　）。

- A. 设备名
- B. 文件系统类型
- C. 挂载选项
- D. 挂载点

</div>

??? tip "答案与解析"
    **答案：D**

    六个字段依次是：设备、挂载点、类型、选项、dump、检查顺序。

    考查：fstab 字段 · 认知层次：理解 · [回看 8.2.4](chapters/08-storage/index.md#824)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**9.** `ss` 输出中某服务的监听地址是 `127.0.0.1:8000`，说明（　　）。

- A. 只有服务器本机能访问它，外面的电脑连不上
- B. 任何电脑都能访问它
- C. 它使用的是 IPv6
- D. 防火墙已经放行了 8000 端口

</div>

??? tip "答案与解析"
    **答案：A**

    `127.0.0.1` 是本机回环地址，只接受本机发起的连接；`0.0.0.0` 才表示所有网卡都接受连接。监听地址和防火墙是两回事。

    考查：监听地址 · 认知层次：理解 · [回看 9.3](chapters/09-network/index.md#93)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**10.** 执行 `bash test.sh a "b c" d` 时，脚本中 `$#` 的值是（　　）。

- A. 1
- B. 2
- C. 4
- D. 3

</div>

??? tip "答案与解析"
    **答案：D**

    参数是 `a`、`b c`、`d` 三个，带引号的 `"b c"` 算一个参数。

    考查：位置参数 · 认知层次：应用 · [回看 10.2.5](chapters/10-shell-script/index.md#1025)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**11.** 星火小组要选一个系统装在长期运行的服务器上，最合适的是（　　）。

- A. Ubuntu 25.10
- B. Ubuntu 24.04 LTS
- C. CentOS 7
- D. Windows 11 家庭版

</div>

??? tip "答案与解析"
    **答案：B**

    服务器要选 LTS 版，24.04 LTS 有 5 年标准维护。25.10 是普通版，只维护 9 个月左右；CentOS 7 已于 2024 年 6 月停止维护；Windows 11 家庭版不是服务器系统。

    考查：服务器版与 LTS · 认知层次：应用 · [回看 1.4.4](chapters/01-intro/index.md#144)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**12.** 要查看 `/etc/passwd` 文件的格式说明，应该运行（　　）。

- A. `man passwd`
- B. `passwd --help`
- C. `man 5 passwd`
- D. `help passwd`

</div>

??? tip "答案与解析"
    **答案：C**

    man 手册第 5 章是配置文件的格式。`man passwd` 默认打开第 1 章，是改密码的 `passwd` 命令；`passwd --help` 也是命令的帮助；`help` 只能查 bash 内置命令。

    考查：man 手册的章节 · 认知层次：应用 · [回看 2.4.2](chapters/02-command-line/index.md#242)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**13.** 只查看日志文件 `app.log` 的最后 20 行，正确的命令是（　　）。

- A. `head -n 20 app.log`
- B. `cat -20 app.log`
- C. `tail -n 20 app.log`
- D. `less -20 app.log`

</div>

??? tip "答案与解析"
    **答案：C**

    `tail` 显示末尾，`head` 显示开头，`-n 20` 指定行数。

    考查：head 与 tail · 认知层次：应用 · [回看 3.5.1](chapters/03-files/index.md#351)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**14.** 要显示 `app.conf` 中**不是**以 `#` 开头的行，应使用（　　）。

- A. `grep "#" app.conf`
- B. `grep -v "^#" app.conf`
- C. `grep -c "^#" app.conf`
- D. `grep "#$" app.conf`

</div>

??? tip "答案与解析"
    **答案：B**

    `^#` 匹配以 `#` 开头的行，`-v` 反向显示不匹配的行。C 只统计注释行的行数；D 匹配以 `#` 结尾的行。

    考查：grep -v 与正则表达式 · 认知层次：应用 · [回看 4.5](chapters/04-text/index.md#45)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**15.** 执行 `chmod 644 a.txt` 后，`ls -l` 显示的权限是（　　）。

- A. `-rw-r--r--`
- B. `-rwxr--r--`
- C. `-rw-rw-r--`
- D. `-r--r--r--`

</div>

??? tip "答案与解析"
    **答案：A**

    6 = rw-，4 = r--，4 = r--。

    考查：权限数字换算 · 认知层次：应用 · [回看 5.5.2](chapters/05-users/index.md#552)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**16.** `sudo apt remove nginx` 与 `sudo apt purge nginx` 的区别是（　　）。

- A. `remove` 需要 sudo，`purge` 不需要
- B. `remove` 只删依赖，`purge` 只删程序
- C. `purge` 会把配置文件一起删除，`remove` 保留配置文件
- D. 两者完全相同

</div>

??? tip "答案与解析"
    **答案：C**

    `remove` 删除程序但保留 `/etc` 下的配置文件，`dpkg -l` 中状态为 `rc`；`purge` 连配置文件一起删掉。

    考查：remove 与 purge · 认知层次：理解 · [回看 6.3.4](chapters/06-packages/index.md#634)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**17.** 只查看 xinghuo 服务最近 20 行日志的命令是（　　）。

- A. `sudo systemctl log xinghuo 20`
- B. `sudo journalctl -u xinghuo -n 20`
- C. `sudo tail -20 xinghuo`
- D. `sudo journalctl -f 20 xinghuo`

</div>

??? tip "答案与解析"
    **答案：B**

    `journalctl -u 服务名` 只看这个服务的日志，`-n 20` 显示最后 20 行；`-f` 是实时跟踪。

    考查：journalctl · 认知层次：应用 · [回看 7.5.3](chapters/07-processes/index.md#753)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**18.** 要把逻辑卷 `/dev/vg_ai/lv_models` 增加 3 GB，并同时扩大其上的文件系统，应使用（　　）。

- A. `sudo lvcreate -L +3G /dev/vg_ai/lv_models`
- B. `sudo vgextend -L +3G vg_ai`
- C. `sudo lvextend -r -L +3G /dev/vg_ai/lv_models`
- D. `sudo resize2fs -L +3G /dev/vg_ai/lv_models`

</div>

??? tip "答案与解析"
    **答案：C**

    `lvextend` 扩大逻辑卷，`-r` 同时扩大文件系统；`vgextend` 是把新的物理卷加进卷组。

    考查：LVM 扩容 · 认知层次：应用 · [回看 8.3.3](chapters/08-storage/index.md#833)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**19.** 用 `ssh-keygen -t ed25519` 生成密钥后，应该放到服务器上的是（　　）。

- A. `~/.ssh/id_ed25519`
- B. `~/.ssh/id_ed25519.pub`
- C. `~/.ssh/known_hosts`
- D. `/etc/ssh/sshd_config`

</div>

??? tip "答案与解析"
    **答案：B**

    `.pub` 是公钥（锁），放到服务器的 `~/.ssh/authorized_keys` 里；不带 `.pub` 的是私钥（钥匙），只能留在自己电脑上。

    考查：密钥对 · 认知层次：理解 · [回看 9.5.2](chapters/09-network/index.md#952)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**20.** 判断 `/backup` 是否存在并且是目录，应使用（　　）。

- A. `[ -f /backup ]`
- B. `[ -z /backup ]`
- C. `[ -d /backup ]`
- D. `[ -x /backup ]`

</div>

??? tip "答案与解析"
    **答案：C**

    `-d` 判断目录，`-f` 判断普通文件，`-z` 判断字符串为空，`-x` 判断可执行。

    考查：文件测试 · 认知层次：记忆 · [回看 10.3.1](chapters/10-shell-script/index.md#1031)
    { .quiz-meta }

**二、多项选择题**（每题 4 分）

<div class="quiz quiz-multi" data-answer="AC" markdown>

**1.** 与 `ls -l -a -h` 效果相同的有（　　）。

- A. `ls -lah`
- B. `ls -l-a-h`
- C. `ls -hal`
- D. `ls - lah`

</div>

??? tip "答案与解析"
    **答案：AC**

    多个短选项可以合并在一个减号后面，字母顺序一般不影响结果。B 中 `-l-a-h` 里的第二个减号被当成了选项字母，报错 `ls: invalid option -- '-'`；D 中减号后面多了空格。

    考查：选项的写法 · 认知层次：应用 · [回看 2.2.2](chapters/02-command-line/index.md#222)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BD" markdown>

**2.** 能把命令的正常输出和报错信息都写进 `all.txt` 的写法有（　　）。

- A. `命令 > all.txt`
- B. `命令 > all.txt 2>&1`
- C. `命令 2> all.txt`
- D. `命令 &> all.txt`

</div>

??? tip "答案与解析"
    **答案：BD**

    A 只写入标准输出，C 只写入标准错误。`> 文件 2>&1` 和 `&> 文件` 都是两者一起写入。

    考查：错误重定向 · 认知层次：应用 · [回看 4.2.3](chapters/04-text/index.md#423)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**3.** 关于把 Ubuntu 的软件源换成国内镜像站，下列说法正确的有（　　）。

- A. 镜像站的软件包和官方相同，换源主要是为了下载更快
- B. 换源后不需要运行 `apt update`
- C. 修改前应先备份配置文件
- D. 换源实际上就是修改 `URIs` 一行的地址

</div>

??? tip "答案与解析"
    **答案：ACD**

    镜像站完整复制官方源，签名也一样；改完必须 `sudo apt update` 下载新源的索引。

    考查：换源 · 认知层次：理解 · [回看 6.2.2](chapters/06-packages/index.md#622)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**4.** 关于修改 `/etc/fstab`，下列做法正确的有（　　）。

- A. 修改前先备份
- B. 数据盘加 `nofail` 选项
- C. 改完立刻重启，看能不能开机
- D. 改完用 `sudo findmnt --verify` 和 `sudo mount -a` 检查

</div>

??? tip "答案与解析"
    **答案：ABD**

    不检查就重启，万一写错可能进入紧急模式。应先用 `findmnt --verify`、`mount -a` 检查无误再重启。

    考查：fstab 安全 · 认知层次：评价 · [回看 8.2.4](chapters/08-storage/index.md#824)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**5.** 下列关于退出状态的说法，正确的有（　　）。

- A. 退出状态为 0 表示命令执行成功
- B. `$?` 保存的是脚本的第一个参数
- C. `命令1 && 命令2` 只有命令 1 成功时才执行命令 2
- D. `if` 根据其后命令的退出状态决定执行哪个分支

</div>

??? tip "答案与解析"
    **答案：ACD**

    `$?` 是上一条命令的退出状态，第一个参数是 `$1`。

    考查：退出状态 · 认知层次：理解 · [回看 10.2.6](chapters/10-shell-script/index.md#1026)
    { .quiz-meta }

**三、判断题**（每题 1 分）

<div class="quiz quiz-judge" data-answer="√" markdown>

**1.** 提示符最后一个字符是 `#`，说明当前用户是超级管理员 root。

</div>

??? tip "答案与解析"
    **答案：√**

    `$` 表示普通用户，`#` 表示 root。看到 `#` 时操作要格外小心。

    考查：命令提示符 · 认知层次：记忆 · [回看 1.6.1](chapters/01-intro/index.md#161)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**2.** 在终端里直接用 `alias` 定义的别名，关闭终端后重新打开仍然有效。

</div>

??? tip "答案与解析"
    **答案：×**

    直接定义的别名只对当前终端有效。要永久生效，需要写进 `~/.bashrc`。

    考查：别名 · 认知层次：理解 · [回看 2.7.4](chapters/02-command-line/index.md#274)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**3.** Linux 根据文件的扩展名判断文件类型，把 `a.txt` 改名为 `a.png` 后它就成了图片。

</div>

??? tip "答案与解析"
    **答案：×**

    Linux 不依赖扩展名，改名不会改变文件内容。`file` 命令通过读取内容判断类型。

    考查：file 命令 · 认知层次：理解 · [回看 3.5.3](chapters/03-files/index.md#353)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**4.** 不加 `-n` 时，`sort` 会把 2、3、10 排成 2、3、10 的顺序。

</div>

??? tip "答案与解析"
    **答案：×**

    不加 `-n` 按字符排序，结果是 10、2、3。按数字排序要用 `sort -n`。

    考查：sort -n · 认知层次：理解 · [回看 4.4.3](chapters/04-text/index.md#443)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**5.** 用 `usermod -aG` 把用户加入新组后，该用户已经打开的终端立即获得新组的权限。

</div>

??? tip "答案与解析"
    **答案：×**

    组成员关系在登录时读取，需要退出重新登录（或重新 `su -`）才生效。

    考查：组成员生效 · 认知层次：理解 · [回看 5.3.4](chapters/05-users/index.md#534)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**6.** 遇到 `externally-managed-environment` 报错时，加上 `--break-system-packages` 参数重新安装是推荐的做法。

</div>

??? tip "答案与解析"
    **答案：×**

    这个参数会强行往系统 Python 里装库，可能破坏系统工具。正确做法是建虚拟环境。

    考查：系统 Python 保护 · 认知层次：评价 · [回看 6.5.2](chapters/06-packages/index.md#652)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**7.** crontab 中星期字段的 0 表示星期一。

</div>

??? tip "答案与解析"
    **答案：×**

    0 和 7 都表示星期日，1 是星期一。

    考查：cron 表达式 · 认知层次：记忆 · [回看 7.6.1](chapters/07-processes/index.md#761)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**8.** 用 LVM 管理的逻辑卷可以在不卸载、不停服务的情况下扩大容量。

</div>

??? tip "答案与解析"
    **答案：√**

    `lvextend -r` 支持在线扩容，ext4 和 xfs 都支持在线扩大。

    考查：LVM 在线扩容 · 认知层次：理解 · [回看 8.3.3](chapters/08-storage/index.md#833)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**9.** ufw 中后添加的规则优先级更高，所以 `sudo ufw deny from 203.0.113.66` 一定能封住这个地址的 SSH 连接。

</div>

??? tip "答案与解析"
    **答案：×**

    ufw 从上往下匹配，第一条对上的生效。新规则默认加在最后，排在 `OpenSSH ALLOW` 后面就不起作用，要用 `sudo ufw insert 1 deny from 203.0.113.66` 插到最前面。

    考查：规则顺序 · 认知层次：分析 · [回看 9.7.3](chapters/09-network/index.md#973)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**10.** 在脚本中使用一个没有定义的变量，bash 默认会报错并停止执行。

</div>

??? tip "答案与解析"
    **答案：×**

    默认得到空值，不报错，这正是它危险的地方。加了 `set -u` 才会报错停止。

    考查：空变量 · 认知层次：理解 · [回看 10.2.1](chapters/10-shell-script/index.md#1021)
    { .quiz-meta }

**四、简答题**（每题 10 分）

**1.** 小许运行 `systemctl status xinghuo`，看到 `Active: activating (auto-restart) (Result: exit-code)` 和 `(code=exited, status=203/EXEC)`。说明这是什么情况，应该怎样排查。

??? tip "答案与解析"
    **参考答案：** 服务启动失败，systemd 正在按 `Restart=on-failure` 不断尝试重启。`203/EXEC` 表示 systemd 无法执行 `ExecStart` 指定的程序：路径写错、文件不存在或没有执行权限。排查：`cat /etc/systemd/system/xinghuo.service` 看 `ExecStart`，用 `ls -l` 检查那个路径是否存在（比如是不是把 `venv` 写成了 `env`）；改正后 `sudo systemctl daemon-reload`，再 `sudo systemctl restart xinghuo`，用 `systemctl status` 和 `sudo journalctl -u xinghuo -n 20` 确认。

    考查：服务故障排查 · 认知层次：分析 · [回看 7.5.4](chapters/07-processes/index.md#754)
    { .quiz-meta }

**2.** 用户反映服务器很卡。`uptime` 显示 4 核 CPU 的负载为 6.2，`top` 中 `us` 只有 3%，`wa` 为 45%，`vmstat` 中 `b` 列长期为 4。分析原因，并说明下一步该怎么做。

??? tip "答案与解析"
    **参考答案：** 负载 6.2 超过核心数 4，但 us 很低，说明负载不是 CPU 计算造成的；wa 高达 45%，`b` 列有 4 个进程在等硬盘（D 状态，它们也计入负载），所以瓶颈在**硬盘读写**。下一步：用 `iostat -x 2` 看哪块硬盘的 %util 接近 100%、读还是写多；在 `top` 中找状态为 D 的进程，或用 `sudo iotop`（需安装）看是哪个进程在大量读写；确认是否有异常程序（如疯狂写日志），停掉它或调整它的日志级别，必要时把数据放到更快的硬盘上。

    考查：性能排查 · 认知层次：分析 · [回看 8.6.1](chapters/08-storage/index.md#861)
    { .quiz-meta }

**五、实操题**（每题 10 分）

**1.** 在自己的 Ubuntu 中完成并写出命令：① 查看本机的 IP 地址、默认网关和 DNS 服务器；② 查出 `www.ubuntu.com` 对应的一个 IP 地址；③ 列出所有正在监听的 TCP 端口及进程，找出 SSH 服务的端口；④ 在 `/etc/hosts` 中添加 `127.0.0.1 xinghuo.test`，并用 `ping` 验证；⑤ 用 ufw 放行 SSH 和 80 端口后启用防火墙，并以带编号的形式查看规则。

??? tip "答案与解析"
    **参考做法：** ① `ip -br addr`（或 `ip addr`），`ip route` 看 `default via` 后面的网关，`resolvectl dns`；② `resolvectl query www.ubuntu.com`（或 `nslookup www.ubuntu.com`）；③ `sudo ss -tlnp`，找到 sshd 所在行，一般是 `0.0.0.0:22`；④ `echo "127.0.0.1 xinghuo.test" | sudo tee -a /etc/hosts`，`ping -c 2 xinghuo.test`，回应来自 127.0.0.1；⑤ `sudo ufw allow OpenSSH`，`sudo ufw allow 80/tcp`，`sudo ufw enable`（输入 y），`sudo ufw status numbered`。WSL 中第 ⑤ 步可以照做，但外层还有 Windows 防火墙；做完后如不需要可以 `sudo ufw disable`。

    考查：网络配置综合 · 认知层次：应用 · [回看 9.1](chapters/09-network/index.md#91)
    { .quiz-meta }
