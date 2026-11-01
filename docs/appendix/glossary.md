---
title: 附录 D 术语表
description: 本书主要术语的中英文名称、简明定义和例子，按章节顺序排列
---

# 附录 D 术语表

本表按章节顺序列出本书的主要术语，每个术语给出英文名称、简明定义和例子。正文中带虚线下划线的术语，把鼠标停在上面就能看到定义，点击可以跳到本表。

通用术语（如“过拟合”“精确率”）的译名和定义以本系列教材共用的《系列公共术语表》为准，各书保持一致。

## 第 1 章 认识 Linux 与搭建学习环境

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-操作系统"></span>操作系统 | Operating System, OS | 管理计算机硬件和软件资源、为应用程序和用户提供服务的系统软件 | Windows、Ubuntu、Android |
| <span id="g-开源"></span>开源 | Open Source | 公开程序的源代码，允许任何人在遵守许可证的前提下查看、修改和再发布 | Linux 内核的源代码可以在网上免费下载 |
| <span id="g-Unix"></span>Unix | Unix | 1969 年贝尔实验室开发的多用户操作系统，Linux 的设计思想大多来自它 | “一切皆文件”“小工具组合”都源自 Unix |
| <span id="g-GNU-计划"></span>GNU 计划 | GNU Project | 1983 年斯托曼发起的自由软件项目，目标是编写一套完全自由的类 Unix 操作系统 | ls、cp、grep、bash 都是 GNU 软件 |
| <span id="g-GPL"></span>GPL | GNU General Public License | GNU 通用公共许可证，允许自由使用、修改和发布软件，但发布修改版必须同样公开源代码 | Linux 内核采用 GPL 第 2 版 |
| <span id="g-内核"></span>内核 | Kernel | 操作系统最核心的部分，直接管理硬件，为上层程序提供进程、内存、文件、设备和网络等服务 | Ubuntu 24.04 使用 6.8 系列内核 |
| <span id="g-Shell"></span>Shell | Shell | 用户和内核之间的命令解释器，接收用户输入的命令并交给系统执行，常见的是 bash | 在终端里输入 ls，由 bash 找到并启动 ls 程序 |
| <span id="g-系统调用"></span>系统调用 | System Call | 应用程序请求内核提供服务（如读文件、分配内存）的接口 | ls 通过系统调用让内核读出目录内容 |
| <span id="g-发行版"></span>发行版 | Distribution | 把 Linux 内核和各种软件、安装程序、软件包管理工具打包在一起、可以直接安装使用的完整操作系统 | Ubuntu、openEuler、Rocky Linux |
| <span id="g-openEuler"></span>openEuler | openEuler | 华为 2019 年开源、现由开放原子开源基金会孵化的服务器操作系统，使用 rpm 包和 dnf 命令 | openEuler 24.03 LTS |
| <span id="g-LTS"></span>LTS | Long Term Support | 长期支持版本，提供多年的安全更新和维护，适合服务器使用 | Ubuntu 24.04 LTS 标准维护到 2029 年 5 月 |
| <span id="g-WSL"></span>WSL | Windows Subsystem for Linux | Windows 的 Linux 子系统，可以在 Windows 中直接运行 Linux 发行版；WSL2 在轻量虚拟机中运行真正的 Linux 内核 | 用 wsl --install 安装 Ubuntu |
| <span id="g-虚拟机"></span>虚拟机 | Virtual Machine, VM | 用软件在一台物理计算机上模拟出来的完整计算机，有自己的虚拟 CPU、内存和硬盘，可以安装独立的操作系统 | 在 VirtualBox 里装一台 Ubuntu 虚拟机 |
| <span id="g-快照"></span>快照 | Snapshot | 把虚拟机某一时刻的完整状态保存下来，以后可以一键恢复到这个状态 | 做实验前拍快照，弄坏了就恢复 |
| <span id="g-云服务器"></span>云服务器 | Cloud Server | 云计算平台按需出租的虚拟服务器，用户通过网络远程登录和管理 | 阿里云 ECS、华为云 ECS |
| <span id="g-终端"></span>终端 | Terminal | 输入命令、显示结果的文本窗口；终端里运行着 Shell | Ubuntu 的黑色命令窗口 |
| <span id="g-命令提示符"></span>命令提示符 | Command Prompt | Shell 等待用户输入时显示的一行文字，通常包含用户名、主机名和当前目录 | xiaoxu@xinghuo:~$ |
| <span id="g-root"></span>root | root | Linux 中权限最高的超级管理员账号，用户 ID 为 0，可以修改系统的任何文件 | 提示符以 # 结尾时表示当前是 root |

## 第 2 章 命令行入门

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-命令行"></span>命令行 | Command Line Interface, CLI | 通过输入文字命令来操作计算机的界面方式，与用鼠标点击的图形界面相对 | 在终端里输入 ls 列出文件 |
| <span id="g-bash"></span>bash | Bourne Again SHell | GNU 项目开发的 Shell，Ubuntu 和 openEuler 默认使用的命令解释器 | echo $SHELL 显示 /bin/bash |
| <span id="g-选项"></span>选项 | Option | 写在命令名后面、用来调整命令行为的部分，一般以 - 或 -- 开头 | ls -l 中的 -l |
| <span id="g-参数"></span>参数 | Argument | 命令要处理的对象，如文件名或目录名 | ls -l /etc 中的 /etc |
| <span id="g-内置命令"></span>内置命令 | Shell Builtin | bash 自带的命令，不是独立的程序文件，用 help 查看帮助 | cd、pwd、history、alias |
| <span id="g-man-手册"></span>man 手册 | Manual Page | Linux 自带的命令和配置文件说明书，按章节编排，用 man 命令查看 | man ls、man 5 passwd |
| <span id="g-根目录"></span>根目录 | Root Directory | Linux 目录树的最顶层，写作 /，所有文件和目录都在它下面 | cd / 进入根目录 |
| <span id="g-家目录"></span>家目录 | Home Directory | 每个用户专属的目录，普通用户一般是 /home/用户名，简写为 ~ | 小许的家目录是 /home/xiaoxu |
| <span id="g-工作目录"></span>工作目录 | Working Directory | 用户当前所在的目录，也叫当前目录，用 pwd 查看 | 提示符中冒号后面显示的目录 |
| <span id="g-绝对路径"></span>绝对路径 | Absolute Path | 从根目录 / 开始写的完整路径，在任何位置使用都指向同一个文件 | /var/log/nginx |
| <span id="g-相对路径"></span>相对路径 | Relative Path | 从当前目录出发写的路径，不以 / 开头，可以用 . 和 .. | 在 /var 下，log/nginx 指 /var/log/nginx |
| <span id="g-隐藏文件"></span>隐藏文件 | Hidden File | 名字以点开头的文件或目录，ls 默认不显示，要用 ls -a 查看 | .bashrc、.profile |
| <span id="g-Tab-补全"></span>Tab 补全 | Tab Completion | 输入命令或路径的前几个字母后按 Tab 键，由 Shell 自动补全剩余部分 | 输入 cd /va 按 Tab 变成 cd /var/ |
| <span id="g-命令历史"></span>命令历史 | Command History | Shell 记录用户输入过的命令，可以翻出来重复执行 | 按 ↑ 键、history、!25 |
| <span id="g-别名"></span>别名 | Alias | 给一条命令起的简短替代名字，用 alias 定义 | Ubuntu 中 ll 是 ls -alF 的别名 |
| <span id="g-环境变量"></span>环境变量 | Environment Variable | Shell 和程序使用的带名字的设置项，用 $名字 取出它的值 | $HOME、$PATH、$LANG |
| <span id="g-PATH"></span>PATH | PATH | 保存命令查找目录的环境变量，各目录用冒号隔开，Shell 按顺序在其中查找命令 | /usr/local/bin:/usr/bin:/bin |

## 第 3 章 文件与目录管理

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-FHS"></span>FHS | Filesystem Hierarchy Standard | 文件系统层次标准，规定 Linux 根目录下各目录的名称和用途 | /etc 放配置、/var/log 放日志 |
| <span id="g-一切皆文件"></span>一切皆文件 | Everything is a File | Unix/Linux 的设计思想：普通文件、目录、硬件设备、系统信息都以文件的形式出现在目录树上 | 硬盘是 /dev/sda，内存信息是 /proc/meminfo |
| <span id="g-通配符"></span>通配符 | Wildcard | 在命令中匹配一批文件名的特殊字符，由 Shell 先展开再交给命令 | *.log、train_10??.log、截图[12].png |
| <span id="g-inode"></span>inode | Index Node | 索引节点，保存文件的类型、权限、所有者、大小、时间和数据位置等信息，每个文件对应一个，文件名不在其中 | ls -i 显示 inode 编号 |
| <span id="g-硬链接"></span>硬链接 | Hard Link | 指向同一个 inode 的另一个文件名，与原文件完全平等；删除原文件后仍可访问，不能跨分区、不能链接目录 | ln 部署说明.md 硬链接.md |
| <span id="g-软链接"></span>软链接 | Symbolic Link | 也叫符号链接，一个内容为目标路径的特殊文件，类似快捷方式；原文件删除后失效，可以链接目录 | /bin -> usr/bin |
| <span id="g-打包"></span>打包 | Archive | 把多个文件和目录合成一个文件，便于传输和备份，大小基本不变 | tar -cf b.tar xinghuo |
| <span id="g-压缩"></span>压缩 | Compression | 用算法减小文件占用的空间，常用 gzip、bzip2、xz 和 zip | tar -czvf b.tar.gz xinghuo |

## 第 4 章 文本查看、编辑与处理

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-vim"></span>vim | Vi IMproved | Linux 服务器上最常用的终端文本编辑器，分普通模式、插入模式和命令行模式 | vim app.conf，改完 :wq 保存退出 |
| <span id="g-标准输入"></span>标准输入 | Standard Input, stdin | 命令读取数据的通道，编号 0，默认连接键盘 | wc -l < access.log 让 wc 从文件读入 |
| <span id="g-标准输出"></span>标准输出 | Standard Output, stdout | 命令输出正常结果的通道，编号 1，默认连接屏幕 | ls 列出的文件名 |
| <span id="g-标准错误"></span>标准错误 | Standard Error, stderr | 命令输出报错信息的通道，编号 2，默认连接屏幕 | No such file or directory |
| <span id="g-重定向"></span>重定向 | Redirection | 把命令的标准输入、输出或错误从键盘、屏幕改接到文件 | ls > list.txt、find / 2>/dev/null |
| <span id="g-管道"></span>管道 | Pipe | 用竖线符号把前一个命令的标准输出作为后一个命令的标准输入 | ls /etc \| wc -l |
| <span id="g-正则表达式"></span>正则表达式 | Regular Expression | 描述文本模式的规则，用 ^ $ . * [ ] 等符号表示行首、行尾、任意字符等 | ^# 匹配注释行，^$ 匹配空行 |
| <span id="g-sed"></span>sed | Stream Editor | 流编辑器，逐行处理文本，最常用于批量查找替换 | sed -i.bak "s/8000/8080/" app.conf |
| <span id="g-awk"></span>awk | awk | 按列处理文本的工具和语言，$1 表示第一列，$NF 表示最后一列 | awk '{print $1}' access.log |

## 第 5 章 用户、组与权限

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-UID"></span>UID | User ID | 用户编号，系统用它识别用户；root 为 0，普通用户从 1000 开始 | id 显示 uid=1000(xiaoxu) |
| <span id="g-用户组"></span>用户组 | Group | 用户的集合，用来给多个用户统一分配权限，用 GID 编号 | ai-team 组包含三位组员 |
| <span id="g-主组"></span>主组 | Primary Group | 每个用户必有的一个组，记录在 /etc/passwd 第 4 字段，新建文件默认属于它 | xiaoli 的主组是 xiaoli |
| <span id="g-附加组"></span>附加组 | Supplementary Group | 用户除主组外加入的其他组，记录在 /etc/group 的成员列表中 | xiaoli 的附加组是 ai-team |
| <span id="g-sudo"></span>sudo | superuser do | 让授权的普通用户以 root 身份执行单条命令的工具，验证的是用户自己的密码 | sudo apt update |
| <span id="g-文件权限"></span>文件权限 | File Permission | 规定属主、属组、其他人对文件或目录能否读（r）、写（w）、执行（x）的设置 | -rwxr-xr-x 即 755 |
| <span id="g-umask"></span>umask | User File-creation Mask | 权限掩码，从默认最大权限中去掉的位，决定新建文件和目录的默认权限 | umask 0002 时新文件为 664 |
| <span id="g-特殊权限"></span>特殊权限 | Special Permission | SUID、SGID 和粘滞位三种附加权限，分别用数字 4、2、1 表示 | /tmp 的权限 1777 带粘滞位 |

## 第 6 章 软件安装与包管理

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-软件包"></span>软件包 | Package | 把程序文件、配置文件、说明文档和安装信息打包成的一个文件，Ubuntu 用 .deb，openEuler 用 .rpm | tree_2.1.1-2ubuntu3.24.04.2_amd64.deb |
| <span id="g-依赖"></span>依赖 | Dependency | 一个软件包运行时需要的其他软件包；包管理器安装时会自动把缺的依赖一起装上 | htop 依赖 libnl-3-200 |
| <span id="g-软件源"></span>软件源 | Repository | 存放大量软件包和索引的服务器，包管理器从这里查找和下载软件，也叫软件仓库 | archive.ubuntu.com |
| <span id="g-镜像站"></span>镜像站 | Mirror | 完整复制官方软件源并定期同步的服务器，国内常用清华、中科大、阿里云等，用来加快下载 | mirrors.tuna.tsinghua.edu.cn |
| <span id="g-APT"></span>APT | Advanced Package Tool | Debian、Ubuntu 的高级包管理工具，能从软件源搜索、下载、安装、升级、卸载软件并自动处理依赖 | sudo apt install nginx |
| <span id="g-DNF"></span>DNF | Dandified YUM | openEuler、Fedora、RHEL 等 rpm 系发行版的包管理器，是 yum 的新一代，命令用法与 yum 基本相同 | sudo dnf install tree |
| <span id="g-虚拟环境"></span>虚拟环境 | Virtual Environment | 为一个项目单独准备的 Python 运行环境，有自己的 python、pip 和第三方库，与系统和其他项目互不影响 | python3 -m venv venv |
| <span id="g-容器"></span>容器 | Container | 把应用程序和它需要的全部运行环境打包在一起、与系统其他部分隔离运行的技术；镜像是模板，容器是运行起来的实例 | isula run -it openeuler/openeuler:24.03-lts bash |

## 第 7 章 进程、服务与定时任务

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-进程"></span>进程 | Process | 正在运行的程序，系统为它分配内存、CPU 时间等资源，用 PID 编号 | 运行中的 python3 train_sim.py |
| <span id="g-PID"></span>PID | Process ID | 进程编号（Process ID），系统用它区分进程；systemd 的 PID 是 1 | kill 4448 中的 4448 |
| <span id="g-作业"></span>作业 | Job | 在当前终端里启动的任务，Shell 给它编作业号，可以用 jobs、fg、bg 管理前台和后台 | [1] 4448 中的 [1] |
| <span id="g-信号"></span>信号 | Signal | 系统发给进程的通知，如 SIGTERM 请进程结束、SIGKILL 强制结束、SIGHUP 终端断开 | kill -9 发送 SIGKILL |
| <span id="g-服务"></span>服务 | Service | 在后台长期运行、不需要人操作的程序，如 nginx、ssh、cron，由 systemd 统一启动和管理 | nginx.service |
| <span id="g-systemd"></span>systemd | systemd | 现代 Linux 的初始化系统和服务管理器，PID 为 1，负责开机启动各项服务，命令是 systemctl | systemctl status nginx |
| <span id="g-单元文件"></span>单元文件 | Unit File | systemd 管理对象的配置文件，服务的单元文件以 .service 结尾，写明怎样启动、以谁的身份运行、何时启动 | /etc/systemd/system/xinghuo.service |
| <span id="g-cron"></span>cron | cron | 按时间表定时执行任务的服务，每个用户的任务写在 crontab 中，时间由分、时、日、月、周五个字段表示 | 0 2 * * * 表示每天凌晨 2 点 |

## 第 8 章 磁盘、文件系统与系统监控

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-分区"></span>分区 | Partition | 把一块硬盘划分成的若干独立区域，每个分区可以单独格式化和挂载 | /dev/sdb1 是 sdb 的第 1 个分区 |
| <span id="g-文件系统"></span>文件系统 | File System | 在分区上组织和存放文件的方式，格式化就是建立文件系统；Linux 常用 ext4、xfs | sudo mkfs.ext4 /dev/sdb1 |
| <span id="g-挂载"></span>挂载 | Mount | 把一个分区接到目录树的某个目录（挂载点）上，此后读写该目录就是读写这个分区 | sudo mount /dev/sdb1 /data |
| <span id="g-fstab"></span>fstab | File System Table | 文件 /etc/fstab，记录开机时自动挂载哪些分区、挂到哪里，每行 6 个字段 | UUID=…  /data  ext4  defaults,nofail  0  2 |
| <span id="g-LVM"></span>LVM | Logical Volume Manager | 逻辑卷管理，把多块硬盘（物理卷）合成卷组，再从中划分可随时扩容的逻辑卷 | sudo lvextend -r -L +3G /dev/vg_ai/lv_models |
| <span id="g-平均负载"></span>平均负载 | Load Average | 最近 1、5、15 分钟内正在运行和等待 CPU、等待硬盘的进程数的平均值，要和 CPU 核心数比较 | load average: 4.12, 2.30, 1.05 |
| <span id="g-交换空间"></span>交换空间 | Swap | 内存不够时临时借用的硬盘空间，比内存慢得多，大量使用说明内存不足 | /swapfile 2G |
| <span id="g-日志轮转"></span>日志轮转 | Log Rotation | 按时间或大小把日志文件改名、压缩、删除旧的，防止日志塞满硬盘，Linux 用 logrotate 完成 | app.log → app.log.1 → app.log.2.gz |

## 第 9 章 网络配置与远程管理

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-IP-地址"></span>IP 地址 | IP Address | 网络上每台设备的“门牌号”，常见的 IPv4 地址写成 4 段 0～255 的数字，后面的 /24 表示前 3 段是网络号 | inet 10.0.2.15/24 |
| <span id="g-网关"></span>网关 | Gateway | 通往其他网络的“出口”，发往本网段以外的数据都先交给它转发，ip route 里 default via 后面就是默认网关 | default via 10.0.2.2 dev ens4 |
| <span id="g-DNS"></span>DNS | Domain Name System | 域名系统，把 www.ubuntu.com 这样的名字翻译成 IP 地址，像电话簿 | resolvectl query www.ubuntu.com |
| <span id="g-端口"></span>端口 | Port | 同一台主机上区分不同服务的编号（0～65535），像大楼里的房间号；SSH 用 22，网页用 80 | 0.0.0.0:80 由 nginx 监听 |
| <span id="g-SSH"></span>SSH | Secure Shell | 加密的远程登录协议和工具，可以在自己的电脑上安全地操作远方的服务器、传文件 | ssh xiaoxu@203.0.113.10 |
| <span id="g-密钥对"></span>密钥对 | Key Pair | 一起生成的私钥和公钥，公钥像锁可以公开，私钥像钥匙只能自己保管；SSH 用它代替密码登录 | ~/.ssh/id_ed25519 和 id_ed25519.pub |
| <span id="g-防火墙"></span>防火墙 | Firewall | 按规则决定哪些网络连接可以进出主机的程序，规则从上往下匹配，Ubuntu 用 ufw，openEuler 用 firewalld | sudo ufw allow 80/tcp |
| <span id="g-反向代理"></span>反向代理 | Reverse Proxy | 站在应用前面接收用户请求、再转给后面应用的服务器，用户只和它打交道；Nginx 最常用作反向代理 | proxy_pass http://127.0.0.1:8000; |

## 第 10 章 Shell 脚本编程与综合项目

| 术语 | 英文 | 定义 | 例子 |
|---|---|---|---|
| <span id="g-Shell-脚本"></span>Shell 脚本 | Shell Script | 把一组 Shell 命令按顺序写进文本文件，让 bash 自动逐行执行，可以使用变量、判断、循环和函数 | bash check.sh |
| <span id="g-Shebang"></span>Shebang | Shebang | 脚本第一行以 #! 开头的那一行，指定用哪个程序来解释执行这个脚本 | #!/bin/bash |
| <span id="g-变量"></span>变量 | Variable | 给一个值起的名字，用“名字=值”定义（等号两边不能有空格），用 $名字 取出它的值 | name=小许；echo $name |
| <span id="g-位置参数"></span>位置参数 | Positional Parameter | 运行脚本时跟在脚本名后面的参数，在脚本里用 $1、$2 依次取得，$# 是参数个数，$@ 是全部参数 | bash args.sh hello world |
| <span id="g-退出状态"></span>退出状态 | Exit Status | 命令结束时返回的数字，0 表示成功，非 0 表示失败，用 $? 查看，if 和 && 都依据它判断 | ls /nofile; echo $? 显示 2 |
| <span id="g-条件测试"></span>条件测试 | Test | 用 test 或 [ ] 判断文件是否存在、数字大小、字符串是否相等，成立时退出状态为 0；方括号里两边必须有空格 | [ -f /etc/passwd ] |
| <span id="g-循环"></span>循环 | Loop | 让一段命令重复执行：for 依次处理列表里的每一项，while 在条件成立时一直执行 | for svc in ssh nginx; do … done |
| <span id="g-函数"></span>函数 | Function | 给一段命令起个名字，以后用名字调用，可以带参数，避免重复书写 | log() { echo "$1"; } |
