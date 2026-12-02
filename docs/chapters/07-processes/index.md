---
title: 第 7 章 进程、服务与定时任务
description: 理解程序与进程，用 ps、top、pgrep 查看进程，用 kill 和信号结束进程，掌握前台后台与 nohup；用 systemctl 管理系统服务，把 AI 应用写成开机自启的服务，用 journalctl 看日志，用 cron 定时备份
---

# 第 7 章 进程、服务与定时任务

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 实验 1 学时（本章共 3 个实验，★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **解释**程序与进程、PID 与父进程的关系，**说出**进程的几种常见状态（理解）；
2. **会用** `ps aux`、`ps -ef`、`top`、`pgrep` 查看进程，读懂每一列的含义（应用）；
3. **会用** `kill`、`kill -9`、`pkill` 结束进程，**说出** SIGTERM 和 SIGKILL 的区别；会用 `&`、`jobs`、`fg`、`bg`、`nohup` 管理前台和后台任务（应用）；
4. **会用** `systemctl` 启动、停止、重启服务，设置开机自启，用 `journalctl` 查看服务日志；能为自己的程序写一个 `.service` 文件（应用）；
5. **会写** crontab 的五个时间字段，用 `crontab -e` 设置定时任务，知道输出和报错去了哪里（应用）；
6. **说出**系统从开机到登录的大致过程（了解）。

!!! info "先修要求"
    学完第 6 章，已经在 `~/xinghuo` 下建好虚拟环境 `venv`，并能用 `python app.py` 运行情感分析应用。本章还要用到随书源码 `labs/app/train_sim.py`（模拟训练脚本，复制到 `~/xinghuo/app`）和 `labs/ch07/` 下的两个文件。

??? abstract "本章概念清单（8 个，点击查看定义和例子）"
    1. [进程](../../appendix/glossary.md#g-进程)
    2. [PID](../../appendix/glossary.md#g-PID)
    3. [作业](../../appendix/glossary.md#g-作业)
    4. [信号](../../appendix/glossary.md#g-信号)
    5. [服务](../../appendix/glossary.md#g-服务)
    6. [systemd](../../appendix/glossary.md#g-systemd)
    7. [单元文件](../../appendix/glossary.md#g-单元文件)
    8. [cron](../../appendix/glossary.md#g-cron)

## 情景导入

上一章，情感分析应用终于跑起来了。小许很得意，关掉笔记本回家了。第二天一早，方组长在群里问：“网页怎么打不开了？”

小许一查，程序没了。原来，他是在终端里用 `python app.py` 运行的，终端一关，程序跟着就停了。更麻烦的是，机房昨晚断电重启，就算终端没关，服务器重启后也不会有人去把它再运行起来。

老马说：“你看 Nginx，你从来没管过它，它却一直在。因为它是一个**服务**，由系统统一管着：开机自动启动，挂了自动拉起来，日志统一记录。你的应用也该这样。”

方组长又补了一句：“还有，数据目录每天得备份一次，别指望人每天记得。”

这一章，小许要先弄明白“运行中的程序”在 Linux 里叫什么、怎么查看、怎么结束；再把情感分析应用做成开机自启的服务；最后让服务器每天凌晨自动备份数据。

## 7.1 程序与进程 { #71 }

**程序**是存放在硬盘上的文件，比如 `/usr/bin/ls`、`~/xinghuo/app/app.py`；程序运行起来，系统为它分配内存和 CPU 时间，就成了一个[**进程**](../../appendix/glossary.md#g-进程 "正在运行的程序，系统为它分配内存、CPU 时间等资源，用 PID 编号"){ .term }（process）。打个比方：程序是菜谱，进程是照着菜谱正在做菜的厨师。同一份菜谱可以同时有好几个厨师在做，同一个程序也可以同时运行成好几个进程。

每个进程有一个编号，叫 [**PID**](../../appendix/glossary.md#g-PID "进程编号（Process ID），系统用它区分进程；systemd 的 PID 是 1"){ .term }（Process ID），系统、`kill` 命令都靠它认人。进程是由别的进程启动的，启动它的叫**父进程**，父进程的编号叫 **PPID**。所有进程合起来是一棵树，树根是 PID 为 1 的 **systemd**，它是开机后内核启动的第一个进程（7.7 节）。`pstree` 能把这棵树画出来，`-p` 显示 PID：

```text
xiaoxu@xinghuo:~$ pstree -p
systemd(1)-+-agetty(87)
           |-cron(79)
           |-dbus-daemon(80)
           |-nginx(4334)-+-nginx(4335)
           |             |-nginx(4336)
           |             |-nginx(4337)
           |             `-nginx(4338)
           |-systemd-journal(31)
           |-systemd-logind(84)
           |-systemd-resolve(74)
……
```

可以看到 Nginx 有一个主进程（4334）和四个工作进程，主进程负责管理，工作进程负责接待访客。你的电脑上进程会多得多，PID 也不一样。

## 7.2 查看进程 { #72 }

### 7.2.1 `ps`：拍一张快照 { #721 }

`ps`（process status）列出进程，像给系统拍一张快照。不加参数只显示当前终端里的进程：

```text
xiaoxu@xinghuo:~/xinghuo/app$ ps
    PID TTY          TIME CMD
   4407 pts/0    00:00:00 bash
   4441 pts/0    00:00:00 ps
```

只有两个：小许正在用的 Shell（bash），和 `ps` 自己。

先在后台运行模拟训练脚本 `train_sim.py`（它假装在训练模型，每 2 秒一轮，会真的占用 CPU；`&` 的意思 7.3 节讲），再看看全系统的进程。最常用的写法是 `ps aux`（注意没有 `-`）：

```text
xiaoxu@xinghuo:~/xinghuo/app$ python3 train_sim.py 100 2 > train.log &
[1] 4448
xiaoxu@xinghuo:~/xinghuo/app$ ps aux | head -5
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.0  21572 12684 ?        Ss   13:13   0:02 /sbin/init
root          31  0.0  0.1  74896 23708 ?        S<s  13:13   0:00 /usr/lib/systemd/systemd-journald
systemd+      74  0.0  0.0  22124 13344 ?        Ss   13:13   0:00 /usr/lib/systemd/systemd-resolved
root          79  0.0  0.0  10328  2788 ?        Ss   13:13   0:00 /usr/sbin/cron -f -P
xiaoxu@xinghuo:~/xinghuo/app$ ps aux | grep train
xiaoxu      4448 98.8  0.0  21548 10732 pts/0    R    13:52   0:15 python3 train_sim.py 100 2
xiaoxu      4562  0.0  0.0  10180  2244 pts/0    S+   13:52   0:00 grep --color=auto train
```

| 列 | 含义 | 例子里看到的 |
|---|---|---|
| `USER` | 进程属于哪个用户 | 训练脚本是 xiaoxu 运行的 |
| `PID` | 进程编号 | 4448 |
| `%CPU`、`%MEM` | 占用的 CPU、内存百分比 | 98.8% 的 CPU，说明它在全力计算 |
| `RSS` | 实际占用的内存（KB） | 10732 KB，约 10 MB |
| `TTY` | 在哪个终端运行；`?` 表示不属于任何终端（系统服务） | pts/0 |
| `STAT` | 状态（7.2.3 节） | R 表示正在运行 |
| `START`、`TIME` | 启动时刻、累计用了多少 CPU 时间 | 13:52 启动，用了 15 秒 CPU |
| `COMMAND` | 完整的命令 | `python3 train_sim.py 100 2` |

`ps aux | grep train` 是找进程最常用的组合，但结果里总会多一行 `grep` 自己。更省事的是 `pgrep`，按名字找出 PID，`-a` 同时显示完整命令：

```text
xiaoxu@xinghuo:~/xinghuo/app$ pgrep -a python3
4448 python3 train_sim.py 100 2
```

另一种常见写法是 `ps -ef`（带 `-`），多了一列 `PPID`，适合看父子关系：

```text
xiaoxu@xinghuo:~/xinghuo/app$ ps -ef | head -4
UID          PID    PPID  C STIME TTY          TIME CMD
root           1       0  0 13:13 ?        00:00:02 /sbin/init
root          31       1  0 13:13 ?        00:00:00 /usr/lib/systemd/systemd-journald
systemd+      74       1  0 13:13 ?        00:00:00 /usr/lib/systemd/systemd-resolved
xiaoxu@xinghuo:~/xinghuo/app$ ps -ef | grep train_sim | grep -v grep
xiaoxu      4448    4407 98 13:52 pts/0    00:00:15 python3 train_sim.py 100 2
```

训练脚本的 PPID 是 4407，正是上面 `ps` 看到的那个 bash：脚本是在这个 Shell 里启动的。`grep -v grep` 把 grep 自己那一行去掉。

### 7.2.2 `top` 和 `htop`：实时监控 { #722 }

`ps` 是快照，`top` 是“直播”，默认每 3 秒刷新一次，按占用 CPU 从高到低排序。按 `q` 退出。下面是 `top` 的一屏（用 `top -b -n 1` 输出一次，方便印在书上）：

```text
xiaoxu@xinghuo:~/xinghuo/app$ top -b -n 1 | head -12
top - 13:52:35 up 39 min,  0 user,  load average: 0.39, 0.16, 0.14
Tasks:  17 total,   2 running,  15 sleeping,   0 stopped,   0 zombie
%Cpu(s): 24.4 us,  0.0 sy,  0.0 ni, 75.6 id,  0.0 wa,  0.0 hi,  0.0 si,  0.0 st
MiB Mem :  16091.2 total,  14792.6 free,    705.7 used,    883.5 buff/cache
MiB Swap:      0.0 total,      0.0 free,      0.0 used.  15385.5 avail Mem

    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   4448 xiaoxu    20   0   21548  10732   6724 R  90.9   0.1   0:15.67 python3
      1 root      20   0   21572  12684   9468 S   0.0   0.1   0:02.10 systemd
     31 root      19  -1   74896  23708  22624 S   0.0   0.1   0:00.25 systemd+
     74 systemd+  20   0   22124  13344  10532 S   0.0   0.1   0:00.14 systemd+
     79 root      20   0   10328   2788   2536 S   0.0   0.0   0:00.01 cron
```

上面 5 行是全系统的概况：

| 行 | 看什么 |
|---|---|
| 第 1 行 | 当前时间、开机多久（`up 39 min`）、**平均负载**（最近 1、5、15 分钟，第 8 章细讲） |
| `Tasks` | 进程总数，以及运行、睡眠、暂停、僵尸各有多少 |
| `%Cpu(s)` | CPU 时间花在哪：`us` 用户程序、`sy` 系统内核、`id` 空闲、`wa` 等硬盘。这台服务器有 4 个 CPU 核心，训练脚本占满了其中 1 个，所以 `us` 约 25%、`id` 约 75% |
| `MiB Mem` | 内存总量、空闲、已用、缓存（第 8 章细讲） |

下面是进程列表，`%CPU` 一列可以超过 100%（一个进程用了多个核心）。`top` 运行时常用的按键：`P` 按 CPU 排序、`M` 按内存排序、`k` 输入 PID 结束进程、`q` 退出。

第 6 章装的 `htop` 是 `top` 的彩色加强版：上方用彩条显示每个 CPU 核心和内存的占用，可以用方向键选中进程，`F9` 结束进程、`F10` 或 `q` 退出，对新手更友好。

### 7.2.3 进程的状态 { #723 }

`ps` 的 `STAT` 列和 `top` 的 `S` 列表示进程的状态，第一个字母最重要：

| 状态 | 含义 | 比喻 |
|---|---|---|
| `R` | Running，正在运行或排队等 CPU | 厨师正在炒菜 |
| `S` | Sleeping，睡眠，在等某件事（等用户输入、等网络请求） | 厨师在等客人点菜。系统里大多数进程都是 S |
| `D` | 不可中断的睡眠，一般是在等硬盘读写 | 厨师在等冷库开门，叫不应 |
| `T` | Stopped，被暂停了（如按了 Ctrl+Z） | 厨师被叫停，站在原地 |
| `Z` | Zombie，僵尸：进程已经结束，但父进程还没来“收尸” | 厨师下班了，但工牌还没交 |

后面的附加字母：`s` 表示会话首进程，`+` 表示在前台，`<` 表示高优先级。比如 `R+` 就是“在前台运行”，`Ss` 是“睡眠中的会话首进程”（系统服务常见）。

少量僵尸进程不占资源，一般无害；大量僵尸说明父进程程序有缺陷，要重启父进程。

## 7.3 前台与后台 { #73 }

在终端里直接运行一个命令，它在**前台**运行：输出打在屏幕上，终端被它占住，要等它结束才能敲下一条命令。训练模型、拷大文件这种要跑很久的任务，可以放到**后台**运行，终端就能继续用了。

在终端里启动的任务，Shell 把它们叫作[**作业**](../../appendix/glossary.md#g-作业 "在当前终端里启动的任务，Shell 给它编作业号，可以用 jobs、fg、bg 管理前台和后台"){ .term }（job），用作业号 `%1`、`%2` 管理：

| 操作 | 作用 |
|---|---|
| `命令 &` | 直接在后台运行 |
| `Ctrl+Z` | 把前台的作业**暂停** |
| `jobs` | 列出当前终端的作业 |
| `bg` | 让暂停的作业在**后台**继续运行 |
| `fg` | 把作业调回**前台**（有多个时写 `fg %2`） |
| `Ctrl+C` | 中断前台的作业 |

在后台启动训练脚本，Shell 显示作业号 `[1]` 和 PID：

```text
xiaoxu@xinghuo:~/xinghuo/app$ python3 train_sim.py 100 2 > train.log &
[1] 4448
xiaoxu@xinghuo:~/xinghuo/app$ jobs
[1]+  Running                 python3 train_sim.py 100 2 > train.log &
```

**后台任务最好把输出重定向到文件**（这里是 `> train.log`），否则它还会往屏幕上打字，和你敲的命令混在一起。

前台运行时按 `Ctrl+Z` 暂停，再用 `bg` 放到后台：

```text
xiaoxu@xinghuo:~/xinghuo/app$ python3 train_sim.py 100 2
开始训练：共 100 轮，PID 4639
epoch  1/100  loss=0.6365  acc=0.6182
epoch  2/100  loss=0.5546  acc=0.6744
^Z
[1]+  Stopped                 python3 train_sim.py 100 2
xiaoxu@xinghuo:~/xinghuo/app$ ps -o pid,stat,cmd -C python3
    PID STAT CMD
   4639 T    python3 train_sim.py 100 2
xiaoxu@xinghuo:~/xinghuo/app$ bg
[1]+ python3 train_sim.py 100 2 &
xiaoxu@xinghuo:~/xinghuo/app$ epoch  3/100  loss=0.4706  acc=0.7121
jobs
[1]+  Running                 python3 train_sim.py 100 2 &
```

暂停后 `STAT` 是 `T`。`bg` 之后它在后台继续跑，但因为没有重定向，`epoch 3` 那一行直接打在了提示符后面，小许敲的 `jobs` 被挤到了下一行（命令照样有效）。这时用 `fg` 把它叫回前台，再按 `Ctrl+C` 结束：

```text
xiaoxu@xinghuo:~/xinghuo/app$ fg
python3 train_sim.py 100 2
epoch  6/100  loss=0.3184  acc=0.8143
^C收到信号 SIGINT，已保存检查点 checkpoint.txt（第 7 轮），退出。
```

下面的动画把这些操作画成一张状态图，可以反复试。

<iframe class="sim-frame" src="../../sims/proc-states/main.html" height="640" loading="lazy" title="进程状态与信号"></iframe>

动画：进程状态与信号。按钮只在当前状态下能用时才亮；终端提示与编者实测一致；下方表格显示 ps 中的状态、已训练轮数和检查点。
{ .sim-caption }

## 7.4 结束进程：信号 { #74 }

### 7.4.1 `kill` 和信号 { #741 }

`Ctrl+C` 只能结束前台的作业。后台的、别的终端里的、系统里的进程，要用 `kill PID` 结束。`kill` 的本意是给进程发送一个[**信号**](../../appendix/glossary.md#g-信号 "系统发给进程的通知，如 SIGTERM 请进程结束、SIGKILL 强制结束、SIGHUP 终端断开"){ .term }（signal），信号就像递给进程的一张纸条，不同的纸条意思不同。`kill -l` 列出所有信号：

```text
xiaoxu@xinghuo:~$ kill -l | head -4
 1) SIGHUP       2) SIGINT       3) SIGQUIT      4) SIGILL       5) SIGTRAP
 6) SIGABRT      7) SIGBUS       8) SIGFPE       9) SIGKILL     10) SIGUSR1
11) SIGSEGV     12) SIGUSR2     13) SIGPIPE     14) SIGALRM     15) SIGTERM
16) SIGSTKFLT   17) SIGCHLD     18) SIGCONT     19) SIGSTOP     20) SIGTSTP
```

记住下面几个就够了：

| 编号 | 名称 | 怎样发出 | 含义 | 比喻 |
|---|---|---|---|---|
| 15 | SIGTERM | `kill PID`（默认） | 请求结束，程序可以先收拾（保存数据、关闭文件）再退出 | **礼貌地请走** |
| 9 | SIGKILL | `kill -9 PID` | 立即强制结束，程序没有任何机会处理 | **强制拖走** |
| 2 | SIGINT | `Ctrl+C` | 中断，和 SIGTERM 类似 | 喊一声“停” |
| 1 | SIGHUP | 关闭终端、SSH 断线 | 挂断，大多数程序收到后结束 | 电话挂了 |
| 20 | SIGTSTP | `Ctrl+Z` | 暂停 | 叫停 |
| 18 | SIGCONT | `bg`、`fg` | 继续运行 | 继续干活 |

`train_sim.py` 收到 SIGTERM 或 SIGINT 时，会先保存“检查点”（记下训练到了第几轮）再退出。对比 `kill` 和 `kill -9`：

```text
xiaoxu@xinghuo:~/xinghuo/app$ kill 4448
xiaoxu@xinghuo:~/xinghuo/app$
[1]+  Done                    python3 train_sim.py 100 2 > train.log
xiaoxu@xinghuo:~/xinghuo/app$ tail -1 train.log
收到信号 SIGTERM，已保存检查点 checkpoint.txt（第 12 轮），退出。
xiaoxu@xinghuo:~/xinghuo/app$ python3 train_sim.py 100 2 > train.log &
[1] 4709
xiaoxu@xinghuo:~/xinghuo/app$ kill -9 %1
xiaoxu@xinghuo:~/xinghuo/app$
[1]+  Killed                  python3 train_sim.py 100 2 > train.log
xiaoxu@xinghuo:~/xinghuo/app$ tail -2 train.log
开始训练：共 100 轮，PID 4709
epoch  1/100  loss=0.6365  acc=0.6182
```

用 `kill` 时，程序从容地保存了检查点，Shell 报告 `Done`（正常结束）；用 `kill -9` 时，程序当场被结束，日志停在第 1 轮，什么也没保存，Shell 报告 `Killed`。`kill` 后面既可以写 PID，也可以写作业号 `%1`。

**先 `kill`，等几秒还不走，再 `kill -9`。** 直接 `kill -9` 可能造成数据没写完、文件损坏。

两个常见报错：

```text
xiaoxu@xinghuo:~/xinghuo/app$ kill 99999
bash: kill: (99999) - No such process
xiaoxu@xinghuo:~/xinghuo/app$ kill 1
bash: kill: (1) - Operation not permitted
```

`No such process`：没有这个 PID，可能已经结束了，或者 PID 抄错了。`Operation not permitted`：普通用户只能结束自己的进程，结束别人的或系统的进程要 `sudo`。

!!! danger "小心：kill 之前确认 PID"
    `sudo kill -9` 什么进程都能结束。抄错一个数字，可能就把数据库或 SSH 服务结束了，自己也被踢下线。结束之前先用 `ps -p PID -o pid,user,cmd` 确认一下是不是你要找的那个。

### 7.4.2 按名字结束：`pkill` 和 `killall` { #742 }

不想先查 PID，可以按名字结束：

```bash
pkill -f train_sim      # 结束命令行里含 train_sim 的进程（-f 匹配完整命令行）
killall nginx           # 结束所有名叫 nginx 的进程
```

按名字结束很方便，但可能“误伤”同名的其他进程，用之前先用 `pgrep -a 名字` 看看会匹配到谁。

### 7.4.3 `nohup`：退出后继续运行 { #743 }

后台运行的作业仍然属于这个终端。**直接关掉终端窗口或 SSH 断线时**，系统会给终端里的作业发送 SIGHUP 信号，普通的后台作业也会随之结束。编者实测：同时在后台启动两个训练脚本，一个普通启动、一个用 `nohup` 启动，关掉终端后，只有 `nohup` 那个还活着。

`nohup`（no hang up）让命令忽略 SIGHUP 信号：

```text
xiaoxu@xinghuo:~/xinghuo/app$ nohup python3 train_sim.py 30 2 &
[1] 4767
xiaoxu@xinghuo:~/xinghuo/app$ nohup: ignoring input and appending output to 'nohup.out'
```

没有重定向时，输出会追加到当前目录的 `nohup.out`。通常这样写，把输出和报错都存到指定文件：

```bash
nohup python3 train_sim.py 30 2 > train.log 2>&1 &
```

`2>&1` 表示报错（2 号输出）也写到同一个地方（第 4 章 4.2 节）。重新打开终端后，`jobs` 已经看不到它了（它不属于新终端），要用 `pgrep -a python3` 或 `ps aux` 找。

`nohup` 适合临时跑一个长任务。需要长期运行、开机自启、挂了自动重启的程序，应该做成**服务**。

## 7.5 系统服务与 systemd { #75 }

### 7.5.1 服务是什么 { #751 }

[**服务**](../../appendix/glossary.md#g-服务 "在后台长期运行、不需要人操作的程序，如 nginx、ssh、cron，由 systemd 统一启动和管理"){ .term }（service）是在后台长期运行、不需要人操作的程序，比如网页服务器 nginx、远程登录服务 ssh、定时任务服务 cron。它们像大楼的值班保安：开机就上岗，没有人盯着也一直在岗，出了问题有人顶班。这类程序在 Linux 里也叫**守护进程**（daemon），名字常以 `d` 结尾，如 `sshd`、`isulad`。

在 Ubuntu、openEuler 等现代发行版上，统一管理服务的是 [**systemd**](../../appendix/glossary.md#g-systemd "现代 Linux 的初始化系统和服务管理器，PID 为 1，负责开机启动各项服务，命令是 systemctl"){ .term }。它是开机后启动的第一个进程（PID 1），负责按顺序启动所有服务，盯着它们，挂了按设置重启。管理服务的命令是 `systemctl`。

### 7.5.2 `systemctl`：管理服务 { #752 }

| 命令 | 作用 |
|---|---|
| `systemctl status nginx` | 查看状态（普通用户就能看） |
| `sudo systemctl start nginx` | 启动 |
| `sudo systemctl stop nginx` | 停止 |
| `sudo systemctl restart nginx` | 重启（改了配置后常用） |
| `sudo systemctl reload nginx` | 重新加载配置，不中断服务（部分服务支持） |
| `sudo systemctl enable nginx` | 设为**开机自启** |
| `sudo systemctl disable nginx` | 取消开机自启 |
| `sudo systemctl enable --now nginx` | 设为开机自启，并且现在就启动 |
| `systemctl is-active nginx`、`is-enabled nginx` | 只回答“在不在运行”“是不是开机自启” |
| `systemctl list-units --type=service` | 列出正在运行的服务 |

**`start` 和 `enable` 是两回事**：`start` 管“现在”，`enable` 管“以后每次开机”。只 `start` 不 `enable`，重启后服务不会自己起来；只 `enable` 不 `start`，要等下次开机才运行。

```text
xiaoxu@xinghuo:~$ systemctl is-active nginx; systemctl is-enabled nginx
active
enabled
xiaoxu@xinghuo:~$ sudo systemctl stop nginx
xiaoxu@xinghuo:~$ systemctl is-active nginx
inactive
xiaoxu@xinghuo:~$ sudo systemctl start nginx
xiaoxu@xinghuo:~$ sudo systemctl disable nginx
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable nginx
Removed "/etc/systemd/system/multi-user.target.wants/nginx.service".
xiaoxu@xinghuo:~$ sudo systemctl enable nginx
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service → /usr/lib/systemd/system/nginx.service.
```

`start`、`stop` 成功时什么也不显示（没有消息就是好消息）。看 `enable` 的输出就明白了它的原理：在 `multi-user.target.wants` 目录里建一个**软链接**（第 3 章）指向服务的配置文件，开机时 systemd 把这个目录里的服务都启动起来；`disable` 就是删掉这个链接。前两行 `Synchronizing state ... SysV` 是兼容老式启动脚本的提示，不用管。

`systemctl status` 的输出最值得读懂：

```text
xiaoxu@xinghuo:~$ systemctl status nginx
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-11-01 13:41:09 CST; 2min 38s ago
       Docs: man:nginx(8)
……
   Main PID: 3734 (nginx)
……
```

| 行 | 看什么 |
|---|---|
| 第一行的 `●` | 绿色圆点表示正常运行，白色空心 `○` 表示没在运行，红色表示出错 |
| `Loaded` | 配置文件在哪；`enabled` 表示开机自启 |
| `Active` | **最重要**：`active (running)` 正在运行，`inactive (dead)` 已停止，`failed` 出错了；后面是从什么时候开始的 |
| `Main PID` | 主进程的 PID |
| 最后几行 | 最近的日志 |

输出很长时会进入翻页模式，按 `q` 退出；加 `--no-pager` 直接全部输出。

### 7.5.3 `journalctl`：看服务日志 { #753 }

systemd 把所有服务的输出和报错统一收集到日志系统（journal）里，用 `journalctl` 查看。最常用的参数：

| 命令 | 作用 |
|---|---|
| `sudo journalctl -u nginx` | 只看 nginx 服务的日志（u = unit） |
| `sudo journalctl -u nginx -n 20` | 只看最后 20 行 |
| `sudo journalctl -u nginx -f` | 实时跟踪新日志，像 `tail -f`，按 `Ctrl+C` 退出 |
| `sudo journalctl -u nginx --since "1 hour ago"` | 最近一小时的 |
| `sudo journalctl -b` | 本次开机以来的全部日志 |
| `sudo journalctl -p err` | 只看错误级别的日志 |

查看系统日志需要管理员权限（或者在 `adm` 组里），所以一般加 `sudo`。服务起不来时，**第一件事就是看 `systemctl status` 和 `journalctl -u`**，原因几乎都写在里面。

!!! warning "考点"
    `systemctl` 的 `start`、`stop`、`restart`、`status`、`enable`、`disable`，`start` 与 `enable` 的区别，用 `journalctl -u` 查看服务日志，是本章最重要的考点，常以“写出完成某任务的命令”的形式出现。

### 7.5.4 把自己的程序写成服务 { #754 }

要让 systemd 管理情感分析应用，需要写一个[**单元文件**](../../appendix/glossary.md#g-单元文件 "systemd 管理对象的配置文件，服务的单元文件以 .service 结尾，写明怎样启动、以谁的身份运行、何时启动"){ .term }（unit file），告诉它：这个服务叫什么、怎样启动、用谁的身份运行、什么时候启动。随书源码 `labs/ch07/xinghuo.service` 就是：

```ini
[Unit]
Description=Xinghuo sentiment analysis app
After=network.target

[Service]
User=xiaoxu
WorkingDirectory=/home/xiaoxu/xinghuo/app
ExecStart=/home/xiaoxu/xinghuo/venv/bin/gunicorn -w 2 -b 127.0.0.1:8000 app:app
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
```

逐行解释：

| 行 | 含义 |
|---|---|
| `[Unit]` 段 | 服务的说明和启动顺序 |
| `Description=` | 一句话说明，会显示在 `systemctl status` 第一行 |
| `After=network.target` | 等网络准备好之后再启动 |
| `[Service]` 段 | 怎样运行 |
| `User=xiaoxu` | 以 xiaoxu 的身份运行。**不要用 root 运行应用**，万一应用有漏洞，攻击者拿到的也只是普通用户的权限 ← 改成你的用户名 |
| `WorkingDirectory=` | 工作目录，相当于先 `cd` 到这里；`app.log` 会写在这里 |
| `ExecStart=` | 启动命令，**必须写绝对路径**。这里直接用虚拟环境里的 gunicorn，不需要“激活”；`-w 2` 开 2 个工作进程，`-b` 指定监听地址和端口，`app:app` 表示 `app.py` 里的 `app` |
| `Restart=on-failure` | 进程异常退出时自动重启 |
| `RestartSec=3` | 等 3 秒再重启 |
| `[Install]` 段 | `enable` 时用 |
| `WantedBy=multi-user.target` | 开机进入正常的多用户模式时启动它 |

上一章说过，`python app.py` 用的是 Flask 自带的开发服务器，只适合测试；正式运行改用 gunicorn，它更稳定，还能同时开多个工作进程。gunicorn 已经在第 6 章按 `requirements.txt` 装进虚拟环境了。

把它放到 `/etc/systemd/system/`（自己写的服务都放这里），然后：

```text
xiaoxu@xinghuo:~$ sudo cp xinghuo.service /etc/systemd/system/
xiaoxu@xinghuo:~$ sudo systemctl daemon-reload
xiaoxu@xinghuo:~$ sudo systemctl start xinghuo
xiaoxu@xinghuo:~$ systemctl status xinghuo --no-pager
● xinghuo.service - Xinghuo sentiment analysis app
     Loaded: loaded (/etc/systemd/system/xinghuo.service; disabled; preset: enabled)
     Active: active (running) since Sun 2026-11-01 13:53:39 CST; 2s ago
   Main PID: 5146 (gunicorn)
      Tasks: 3 (limit: 19283)
     CGroup: /system.slice/xinghuo.service
             ├─5146 /home/xiaoxu/xinghuo/venv/bin/python3 /home/xiaoxu/xinghuo/venv/bin/gunicorn -w 2 -b 127.0.0.1:8000…
             ├─5147 /home/xiaoxu/xinghuo/venv/bin/python3 /home/xiaoxu/xinghuo/venv/bin/gunicorn -w 2 -b 127.0.0.1:8000…
             └─5148 /home/xiaoxu/xinghuo/venv/bin/python3 /home/xiaoxu/xinghuo/venv/bin/gunicorn -w 2 -b 127.0.0.1:8000…

Nov 01 13:53:39 xinghuo gunicorn[5146]: [2026-11-01 13:53:39 +0800] [5146] [INFO] Starting gunicorn 23.0.0
Nov 01 13:53:39 xinghuo gunicorn[5146]: [2026-11-01 13:53:39 +0800] [5146] [INFO] Listening at: http://127.0.0.…0 (5146)
Nov 01 13:53:39 xinghuo gunicorn[5146]: [2026-11-01 13:53:39 +0800] [5146] [INFO] Using worker: sync
Nov 01 13:53:39 xinghuo gunicorn[5147]: [2026-11-01 13:53:39 +0800] [5147] [INFO] Booting worker with pid: 5147
Nov 01 13:53:39 xinghuo gunicorn[5148]: [2026-11-01 13:53:39 +0800] [5148] [INFO] Booting worker with pid: 5148
Hint: Some lines were ellipsized, use -l to show in full.
xiaoxu@xinghuo:~$ curl localhost:8000/health
{"model":"v2","pid":5148,"status":"ok"}
xiaoxu@xinghuo:~$ sudo systemctl enable xinghuo
Created symlink /etc/systemd/system/multi-user.target.wants/xinghuo.service → /etc/systemd/system/xinghuo.service.
```

三个要点：

1. **新建或修改单元文件后，必须 `sudo systemctl daemon-reload`**，让 systemd 重新读取。忘了的话，`systemctl` 会提醒你：

    ```text
    Warning: The unit file, source configuration file or drop-ins of xinghuo.service changed on disk. Run 'systemctl daemon-reload' to reload units.
    ```

2. 服务有 3 个进程：1 个 gunicorn 主进程（5146）和 2 个工作进程，`/health` 返回的 `pid` 是接待这次请求的工作进程。
3. 最后 `enable`，以后开机就会自动启动。

**验证自动重启**：模拟程序崩溃，用 `kill -9` 强制结束主进程，systemd 会在 3 秒后把它拉起来：

```text
xiaoxu@xinghuo:~$ sudo kill -9 5146
xiaoxu@xinghuo:~$ systemctl status xinghuo --no-pager | head -4
● xinghuo.service - Xinghuo sentiment analysis app
     Loaded: loaded (/etc/systemd/system/xinghuo.service; enabled; preset: enabled)
     Active: activating (auto-restart) (Result: signal) since Sun 2026-11-01 13:53:50 CST; 1s ago
    Process: 5146 ExecStart=/home/xiaoxu/xinghuo/venv/bin/gunicorn -w 2 -b 127.0.0.1:8000 app:app (code=killed, signal=KILL)
xiaoxu@xinghuo:~$ systemctl status xinghuo --no-pager | head -4
● xinghuo.service - Xinghuo sentiment analysis app
     Loaded: loaded (/etc/systemd/system/xinghuo.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-11-01 13:53:53 CST; 1s ago
   Main PID: 5229 (gunicorn)
xiaoxu@xinghuo:~$ sudo journalctl -u xinghuo --no-pager | grep systemd
Nov 01 13:53:39 xinghuo systemd[1]: Started xinghuo.service - Xinghuo sentiment analysis app.
Nov 01 13:53:50 xinghuo systemd[1]: xinghuo.service: Main process exited, code=killed, status=9/KILL
Nov 01 13:53:50 xinghuo systemd[1]: xinghuo.service: Failed with result 'signal'.
Nov 01 13:53:53 xinghuo systemd[1]: xinghuo.service: Scheduled restart job, restart counter is at 1.
Nov 01 13:53:53 xinghuo systemd[1]: Started xinghuo.service - Xinghuo sentiment analysis app.
```

日志清清楚楚：13:53:50 主进程被 SIGKILL 结束，3 秒后（13:53:53）安排重启，服务又起来了，PID 换成了 5229。

**验证开机自启**：运行 `sudo reboot` 重启（WSL 的同学在 Windows 的 PowerShell 里运行 `wsl --shutdown`，再重新打开 Ubuntu），登录后直接查：

```text
xiaoxu@xinghuo:~$ systemctl is-active xinghuo nginx
active
active
xiaoxu@xinghuo:~$ curl -s localhost:8000/health
{"model":"v2","pid":99,"status":"ok"}
```

谁也没有动手，应用已经在运行了。

!!! note "openEuler 怎么做"
    openEuler 同样使用 systemd，`systemctl`、`journalctl` 和单元文件的写法完全相同。几个服务的名字不一样：SSH 服务在 Ubuntu 上叫 `ssh`，在 openEuler 上叫 `sshd`；openEuler 默认开启防火墙服务 `firewalld`（第 9 章）。openEuler 上的应用一般用 dnf 装好后，要自己 `sudo systemctl enable --now 服务名`，不像 Ubuntu 装完就自动启动。

!!! cert "证书考点 · HCIA-openEuler · 进程管理与服务管理"
    进程的概念与状态、`ps`、`top`、`kill`、`nice`（调整优先级，了解），systemd 与 `systemctl` 管理服务，单元文件的结构（`[Unit]`、`[Service]`、`[Install]`），`journalctl` 查看日志，`crontab` 定时任务，属于“系统配置—进程管理、任务管理”部分。详见[证书考点对照](../../certificate.md)。

## 7.6 定时任务 cron { #76 }

### 7.6.1 crontab 的格式 { #761 }

[**cron**](../../appendix/glossary.md#g-cron "按时间表定时执行任务的服务，每个用户的任务写在 crontab 中，时间由分、时、日、月、周五个字段表示"){ .term } 是负责定时任务的服务（上面 `ps aux` 里那个 `/usr/sbin/cron`），它每分钟醒来检查一次：有没有任务到点了？到点就执行。每个用户的定时任务写在自己的 **crontab**（cron table，定时任务表）里，一行一个任务：

```text
分  时  日  月  周  要执行的命令
0   2   *   *   *   /home/xiaoxu/backup.sh >> /home/xiaoxu/backup.log 2>&1
```

| 字段 | 取值 | 说明 |
|---|---|---|
| 分 | 0～59 | |
| 时 | 0～23 | 24 小时制 |
| 日 | 1～31 | 每月几号 |
| 月 | 1～12 | |
| 周 | 0～7 | 星期几，0 和 7 都是星期日 |

每个字段的写法：

| 写法 | 含义 | 例子 |
|---|---|---|
| `*` | 每一个（任意） | 时写 `*` 就是每小时 |
| 数字 | 具体值 | 分写 `30` 就是第 30 分 |
| `a,b` | 列表 | 时写 `8,20` 就是 8 点和 20 点 |
| `a-b` | 范围 | 周写 `1-5` 就是星期一到星期五 |
| `*/n` | 每隔 n | 分写 `*/10` 就是每 10 分钟 |

“算一算”几个常用的：

| 要求 | 写法 |
|---|---|
| 每天凌晨 2 点 | `0 2 * * *` |
| 每 10 分钟 | `*/10 * * * *` |
| 每周一早上 8 点半 | `30 8 * * 1` |
| 工作日晚上 10 点 | `0 22 * * 1-5` |
| 每月 1 号 0 点 | `0 0 1 * *` |
| 每天 8 点和 20 点 | `0 8,20 * * *` |

最常见的错误是把“每天凌晨 2 点”写成 `* 2 * * *`：分钟写了 `*`，结果是 2:00 到 2:59 **每一分钟**都执行，一共 60 次。读 cron 表达式，要从左往右逐个字段读。下面的动画可以随意输入，看它翻译成中文和接下来 5 次执行的时间。

<iframe class="sim-frame" src="../../sims/cron-translator/main.html" height="820" loading="lazy" title="crontab 翻译器"></iframe>

动画：crontab 翻译器。在五个格子里填时间字段，看中文翻译和接下来 5 次执行时间；下方“练一练”把中文写成 cron 表达式。
{ .sim-caption }

!!! warning "考点"
    crontab 五个字段的顺序（分、时、日、月、周）和取值范围，`*`、`,`、`-`、`*/n` 的含义，根据要求写表达式或读出表达式的含义，以及 `crontab -e`、`-l`、`-r` 的作用，是闭卷必考内容。

### 7.6.2 `crontab -e`：编辑定时任务 { #762 }

| 命令 | 作用 |
|---|---|
| `crontab -e` | 编辑自己的定时任务（e = edit） |
| `crontab -l` | 列出自己的定时任务（l = list） |
| `crontab -r` | **删除**自己的全部定时任务（r = remove，没有确认，慎用） |

第一次运行 `crontab -e`，会让你选编辑器（你的电脑上列出的可能更多）：

```text
xiaoxu@xinghuo:~$ crontab -l
no crontab for xiaoxu
xiaoxu@xinghuo:~$ crontab -e
no crontab for xiaoxu - using an empty one

Select an editor.  To change later, run 'select-editor'.
  1. /bin/nano        <---- easiest
  2. /usr/bin/vim.basic

Choose 1-2 [1]: 2
```

选 vim（输入 `2` 回车），打开的文件里是一大段 `#` 开头的说明，最后一行 `# m h  dom mon dow   command` 提示了字段顺序。在最后加上任务，保存退出（`:wq`），看到 `crontab: installing new crontab` 就设置好了。

先用每分钟执行一次来测试：

```text
* * * * * date >> /home/xiaoxu/cron-test.log
```

等两分钟再看：

```text
xiaoxu@xinghuo:~$ cat cron-test.log
Sun Nov  1 13:56:01 CST 2026
Sun Nov  1 13:57:01 CST 2026
```

每分钟的第 01 秒执行了一次。确认能用后，记得用 `crontab -e` 删掉这行测试任务。

### 7.6.3 输出和报错去哪了 { #763 }

cron 在后台执行任务，没有终端，任务的输出和报错原本是用邮件发给用户的。可服务器一般没装邮件程序，cron 就直接丢掉，你什么也看不到。看 cron 的日志：

```text
xiaoxu@xinghuo:~$ sudo journalctl -u cron --no-pager | grep -v pam_unix
Nov 01 13:58:01 xinghuo cron[72]: (xiaoxu) RELOAD (crontabs/xiaoxu)
Nov 01 13:58:01 xinghuo CRON[342]: (xiaoxu) CMD (python3 train_sim.py 1 1 >> /home/xiaoxu/cron-train.log 2>&1)
Nov 01 13:58:01 xinghuo CRON[343]: (xiaoxu) CMD (tar czf /backup/bad-$(date +)
Nov 01 13:58:01 xinghuo CRON[341]: (CRON) info (No MTA installed, discarding output)
```

这是小许测试时写错的两条任务，暴露了 cron 的三个“坑”：

1. **`No MTA installed, discarding output`**：没有邮件程序，输出被丢弃。所以**每条任务都要用 `>> 日志文件 2>&1` 把输出和报错存下来**，出了问题才有据可查。
2. **路径要写全**。cron 执行任务时的工作目录是用户的家目录，`PATH` 也只有最基本的几个目录。第一条任务写的是相对路径 `train_sim.py`，日志里的报错是：

    ```text
    python3: can't open file '/home/xiaoxu/train_sim.py': [Errno 2] No such file or directory
    ```

    在终端里能跑的命令，放进 cron 却失败，大多是这个原因。命令、脚本、文件都写**绝对路径**。

3. **`%` 要写成 `\%`**。第二条任务想用 `$(date +%F)` 在文件名里加日期，但 `%` 在 crontab 里有特殊含义（表示换行），命令在 `%` 处被截断成了 `tar czf /backup/bad-$(date +`，根本执行不了。在 crontab 里要写 `$(date +\%F)`。更省心的办法是把命令写进脚本，crontab 里只调用脚本。

随书源码的 `labs/ch07/backup.sh` 就是这样一个备份脚本（第 10 章会学怎样写），它把 `~/xinghuo/data` 打包成带日期的文件放进 `/backup`，并删除 7 天前的旧备份：

```text
xiaoxu@xinghuo:~$ ~/backup.sh
2026-11-01 13:58:30 备份完成：/backup/data-2026-11-01.tar.gz（128K）
/backup/data-2026-10-22.tar.gz
```

第二行是被删掉的旧备份（10 天前的）。每天凌晨 2 点执行它的 crontab 是：

```text
0 2 * * * /home/xiaoxu/backup.sh >> /home/xiaoxu/backup.log 2>&1
```

系统级的定时任务在 `/etc/crontab` 和 `/etc/cron.d/`、`/etc/cron.daily/` 等目录里，格式多一个“用户名”字段。比如 `/etc/cron.daily/` 下的 `apt-compat`、`dpkg`、`man-db` 是系统每天自动做的维护工作。

??? microvideo "思维工具微课｜凌晨的定时任务，跑了没有？　2 分 34 秒"

    <video class="mv-video" controls preload="none" playsinline poster="../../assets/video/l4.jpg">
      <source src="../../assets/video/l4.mp4" type="video/mp4">
    </video>

    **这一集的思维工具：把错误当线索。** 什么时候用：没人盯着的自动任务。怎么用：让它留话，定期去看。局限：日志只记它知道的。

    **看完选两件做：**

    - 玩一玩：crontab 翻译器。
    - 审一审 AI：让它写任务，看有没有存日志。
    - 想一想自己：查一件“自动”的事。

    <p class="mv-note">本片配音和部分画面由 AI 生成。</p>

## 7.7 系统启动过程 { #77 }

按下电源键到出现登录提示，大致经过这几步：

```mermaid
flowchart LR
  A[加电<br/>BIOS/UEFI 自检] --> B[引导程序<br/>GRUB]
  B --> C[加载内核<br/>Linux kernel]
  C --> D[systemd<br/>PID 1]
  D --> E[按依赖顺序<br/>启动各项服务]
  E --> F[登录提示<br/>或图形界面]
```

1. **BIOS/UEFI**：主板上的固件检查硬件，找到能启动的硬盘；
2. **GRUB**：引导程序，装双系统时选择进 Windows 还是 Linux 的菜单就是它，它把内核加载进内存；
3. **内核**：初始化 CPU、内存、硬盘等硬件，挂载根目录，然后启动第一个进程；
4. **systemd**：PID 为 1，按单元文件里写的依赖关系（如 `After=network.target`），尽量并行地启动所有 `enable` 了的服务；
5. 所有服务启动完成，出现登录提示。

```text
xiaoxu@xinghuo:~$ ps -p 1 -o pid,comm
    PID COMMAND
      1 systemd
xiaoxu@xinghuo:~$ systemctl get-default
graphical.target
```

`target` 是一组服务的集合，代表系统的运行模式：`multi-user.target` 是命令行多用户模式（服务器常用），`graphical.target` 在它的基础上再加图形界面。`systemd-analyze blame` 可以列出每个服务启动用了多久，排查“开机慢”时很有用。

!!! note "WSL 中的 systemd"
    Ubuntu 24.04 的 WSL 版默认已经启用 systemd，本章的 `systemctl` 命令都能用。如果运行 `systemctl` 时提示 `System has not been booted with systemd as init system (PID 1). Can't operate.`，说明没有启用：用 `sudo vim /etc/wsl.conf` 写入两行 `[boot]` 和 `systemd=true`，然后在 Windows PowerShell 里运行 `wsl --shutdown`，再重新打开 Ubuntu。

## 7.8 本章常见问题对照 { #78 }

| 现象 | 原因 | 解决 |
|---|---|---|
| 关掉终端后程序没了 | 前台或普通后台作业随终端结束（SIGHUP） | 临时任务用 `nohup ... &` 或 tmux；长期运行的做成服务 |
| `kill: (1234) - Operation not permitted` | 不是自己的进程 | 确认 PID 无误后 `sudo kill` |
| `kill` 之后进程还在 | 程序在处理 SIGTERM，或者卡住了 | 等几秒；还在就 `kill -9` |
| `jobs` 看不到刚才的后台任务 | 换了终端，作业只属于启动它的终端 | 用 `pgrep -a 名字` 或 `ps aux` 找 |
| `systemctl status` 显示 `status=203/EXEC` | `ExecStart` 的程序路径不对或没有执行权限 | 检查路径是否是绝对路径、文件是否存在 |
| 改了 `.service` 没生效，提示 `Run 'systemctl daemon-reload'` | 没有重新加载单元文件 | `sudo systemctl daemon-reload` 后再 `restart` |
| 服务重启后没有自动起来 | 只 `start` 了，没有 `enable` | `sudo systemctl enable 服务名` |
| `Failed to start xinghu.service: Unit xinghu.service not found.` | 服务名写错，或单元文件没放到 `/etc/systemd/system/` | 检查文件名和位置 |
| 终端能跑的命令，放进 cron 就失败 | cron 的工作目录和 PATH 不同 | 全部写绝对路径，输出重定向到日志文件看报错 |
| cron 任务一点反应都没有 | 时间字段写错，或命令里有没转义的 `%` | 用 crontab 翻译器检查；`%` 写成 `\%`；`sudo journalctl -u cron` 看是否执行了 |
| `System has not been booted with systemd` | WSL 没有启用 systemd | 按 7.7 节的说明启用 |

## 7.9 AI 与 Linux：训练几个小时，断网也不怕 { #79 }

训练一个模型往往要几个小时。如果直接在 SSH 终端里运行，笔记本一合、网络一断，SSH 断开，训练就被 SIGHUP 结束了，白白浪费几个小时的 GPU。两种常用办法：

**办法一：`nohup`**（7.4.3 节）。简单，适合“启动后就不管了”的任务，用 `tail -f train.log` 看进度。

**办法二：tmux**。tmux 是一个“终端里的终端”：在 tmux 里运行的程序，即使你断开连接，也在服务器上的 tmux 里继续运行；下次登录，`attach` 回去，屏幕原样恢复，就像从没离开过。Ubuntu 一般自带 tmux，没有就 `sudo apt install tmux`。

```text
xiaoxu@xinghuo:~/xinghuo/app$ tmux new -s train
```

进入一个新的会话 `train`（屏幕底部多了一条绿色状态栏），在里面运行训练脚本 `python3 train_sim.py 100 2`。然后按 `Ctrl+B`，松开，再按 `d`（detach，脱离），回到原来的终端：

```text
[detached (from session train)]
xiaoxu@xinghuo:~/xinghuo/app$ tmux ls
train: 1 windows (created Sun Nov  1 14:01:38 2026)
xiaoxu@xinghuo:~/xinghuo/app$ pgrep -a python3
452 python3 train_sim.py 100 2
```

这时关掉终端、断开 SSH 都没关系。下次登录后 `tmux attach -t train`，就回到了训练的屏幕：

```text
xiaoxu@xinghuo:~/xinghuo/app$ python3 train_sim.py 100 2
开始训练：共 100 轮，PID 452
epoch  1/100  loss=0.6365  acc=0.6182
epoch  2/100  loss=0.5546  acc=0.6744
epoch  3/100  loss=0.4706  acc=0.7121
epoch  4/100  loss=0.4163  acc=0.7514
epoch  5/100  loss=0.3655  acc=0.7816
……
[train] 0:python3*                                     "xinghuo" 14:01 01-Nov-26
```

训练结束后在会话里输入 `exit`，会话就关闭了。算法工程师几乎每天都在用 tmux：一个会话跑训练、一个看 GPU（第 8 章的 `nvidia-smi`）、一个看日志。

还要记住：训练脚本最好像 `train_sim.py` 一样定期保存**检查点**。这样即使被 `kill -9` 或者断电，也能从最近的检查点接着训练，而不是从头再来。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 7-1 | ★ 必做 | 20 分钟 | 管住进程：后台运行模拟训练脚本，用 ps、top 找到它，暂停、继续、结束 |
    | 实验 7-2 | ★ 必做 | 25 分钟 | 让 AI 应用开机自启：写 .service 文件，启用、验证自动重启和开机自启，用 journalctl 看日志 |
    | 实验 7-3 | ☆ 选做 | 20 分钟 | 每天自动备份：用 crontab 定时运行备份脚本，保留执行记录 |

    实验文件在随书源码的 `labs/app/train_sim.py` 和 `labs/ch07/`。运行结果是编者在 Ubuntu 24.04 上实际运行得到的，PID 和时间以你的电脑为准。

### 实验 7-1 ★ 管住进程 { #7-1 }

**实验目的**

1. 会用 `ps aux`、`pgrep`、`top` 找到进程，读懂 PID、%CPU、STAT 等列；
2. 会用 `&`、`Ctrl+Z`、`jobs`、`bg`、`fg` 切换前台和后台；
3. 会用 `kill`、`kill -9` 结束进程，比较两者的区别。

**实验环境**：Ubuntu 24.04；也可以先用[进程状态与信号](../../sims/proc-states/index.md)动画预习。

**实验数据**：`labs/app/train_sim.py`，复制到 `~/xinghuo/app/`。它只用 Python 自带的模块，不需要激活虚拟环境。

**实验步骤**

第一档 · 跑通：

1. **后台启动并找到它。**

    ```bash
    cd ~/xinghuo/app
    python3 train_sim.py 100 2 > train.log &
    jobs
    pgrep -a python3
    ps aux | grep train_sim
    ```

    记下 PID、%CPU、STAT。

2. **用 top 观察。** 运行 `top`，找到 python3 那一行，看它的 `%CPU`；按 `M` 再按 `P` 切换排序方式，按 `q` 退出。在另一个终端运行 `tail -f ~/xinghuo/app/train.log` 看训练进度（`Ctrl+C` 退出 tail）。
3. **礼貌地结束。** `kill PID`，再 `tail -1 train.log` 和 `cat checkpoint.txt`，看程序是否保存了检查点。
4. **前台 → 暂停 → 后台 → 前台。**

    ```bash
    python3 train_sim.py 100 2      # 看到两三轮输出后按 Ctrl+Z
    jobs
    ps -o pid,stat,cmd -C python3   # 看 STAT
    bg                              # 在后台继续，输出仍会打在屏幕上
    fg                              # 调回前台，再按 Ctrl+C
    ```

第二档 · 改一改：

1. 再后台启动一次，用 `kill -9 %1` 结束，对比 Shell 的提示（`Done` 还是 `Killed`）和 `train.log` 的最后一行。
2. 普通后台启动一个、用 `nohup ... > train2.log 2>&1 &` 启动一个，然后**直接关掉终端窗口**，重新打开后用 `pgrep -a python3` 看哪个还活着。最后用 `pkill -f train_sim` 把剩下的结束。
3. 运行 `kill 1`，记下报错并解释。

第三档 · 挑战（选做）：用 tmux 新建会话 `train`，在里面运行训练脚本，`Ctrl+B` `d` 脱离，关掉终端，重新打开后 `tmux attach -t train` 回去，看训练是否一直在进行。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 训练脚本的 PID、%CPU、STAT | |
| `top` 中 `%Cpu(s)` 一行的 us 和 id | |
| `kill` 后 train.log 最后一行、checkpoint.txt 内容 | |
| Ctrl+Z 后 `ps` 中的 STAT | |
| `kill -9` 后 Shell 的提示和 train.log 最后一行 | |
| 关掉终端后还活着的是哪一个 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `python3: can't open file ... train_sim.py` | 不在 `~/xinghuo/app` 目录，或没复制文件 | `cd ~/xinghuo/app`，`ls` 确认 |
| `bg` 后屏幕一直冒输出，敲命令很乱 | 没有重定向输出 | 照样能敲命令；或者 `fg` 后 `Ctrl+C` 结束重来 |
| `bash: fg: current: no such job` | 当前终端没有作业 | 用 `jobs` 确认；作业只属于启动它的终端 |
| `top` 里找不到 python3 | 训练已结束，或排在后面 | 用 `pgrep` 确认它还在；按 `P` 按 CPU 排序 |

**思考与练习**

1. 为什么训练脚本收到 `kill` 能保存检查点，收到 `kill -9` 却不能？
2. 关掉终端为什么会结束普通后台作业？`nohup` 做了什么让它活下来？

**实验报告要求**：提交记录表，附 `top` 界面截图。

### 实验 7-2 ★ 让 AI 应用开机自启 { #7-2 }

**实验目的**

1. 能读懂并修改一个 `.service` 单元文件；
2. 会用 `systemctl` 的 `daemon-reload`、`start`、`status`、`enable` 把应用做成服务；
3. 会验证自动重启和开机自启，用 `journalctl -u` 查看服务日志。

**实验环境**：Ubuntu 24.04（WSL 需已启用 systemd，见 7.7 节），已完成实验 6-2。

**实验数据**：`labs/ch07/xinghuo.service`。

**实验步骤**

第一档 · 跑通：

1. **改单元文件。** 把 `xinghuo.service` 复制到家目录，用 vim 打开，把 `User=` 和三处 `/home/xiaoxu` 改成你自己的用户名和路径；确认 `ExecStart` 里的 gunicorn 存在：`ls -l ~/xinghuo/venv/bin/gunicorn`。
2. **安装并启动。**

    ```bash
    sudo cp ~/xinghuo.service /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl start xinghuo
    systemctl status xinghuo
    curl localhost:8000/health
    ```

3. **设为开机自启。** `sudo systemctl enable xinghuo`，记下它创建的软链接。
4. **看日志。** `sudo journalctl -u xinghuo -n 20`；再开一个终端运行 `sudo journalctl -u xinghuo -f`，在原来的终端发一次 `curl localhost:8000/health`，看日志窗口有没有新内容（gunicorn 默认不记录每次访问，没有新内容是正常的；应用自己的日志在 `~/xinghuo/app/app.log`，用 `tail` 看）。

第二档 · 改一改：

1. **验证自动重启。** 记下 `Main PID`，`sudo kill -9 主进程PID`，立刻 `systemctl status xinghuo` 看 `Active` 一行，3 秒后再看一次；用 `sudo journalctl -u xinghuo | grep systemd` 找到重启的记录。
2. **验证开机自启。** 重启系统（虚拟机、云服务器 `sudo reboot`；WSL 在 PowerShell 运行 `wsl --shutdown` 后重新打开），登录后直接 `systemctl is-active xinghuo` 和 `curl localhost:8000/health`。
3. **制造一个故障。** 用 `sudo vim` 把 `ExecStart` 里的 `venv` 改成 `env`，`daemon-reload` 后 `restart`，看 `status` 里的 `status=203/EXEC`；改回来，再 `daemon-reload` 和 `restart`。

第三档 · 挑战（选做）：把 `-w 2` 改成 `-w 4`，重新加载并重启，用 `systemctl status xinghuo` 数一数进程数量；用 `pstree -p | grep gunicorn` 看主进程和工作进程的父子关系。

**运行结果（参考）**

```text
xiaoxu@xinghuo:~$ systemctl status xinghuo --no-pager | head -4
● xinghuo.service - Xinghuo sentiment analysis app
     Loaded: loaded (/etc/systemd/system/xinghuo.service; enabled; preset: enabled)
     Active: activating (auto-restart) (Result: exit-code) since Sun 2026-11-01 13:54:11 CST; 1s ago
    Process: 5307 ExecStart=/home/xiaoxu/xinghuo/env/bin/gunicorn -w 2 -b 127.0.0.1:8000 app:app (code=exited, status=203/EXEC)
```

这是故障 3 的样子：`env` 目录不存在，systemd 找不到要执行的程序（203/EXEC），每 3 秒重试一次，`Active` 一直在 `activating (auto-restart)`。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| `systemctl status xinghuo` 的 Active 行和 Main PID | |
| `enable` 创建的软链接 | |
| `kill -9` 后 Active 行的变化，新的 Main PID | |
| journalctl 中重启的那一行 | |
| 重启系统后 `systemctl is-active xinghuo` 的结果 | |
| 故障 3 的 status 码和原因 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `status=203/EXEC` | `ExecStart` 路径不对 | 用 `ls -l` 检查 gunicorn 的完整路径 |
| `status=217/USER` | `User=` 写的用户不存在 | 改成你的用户名 |
| `status=200/CHDIR` | `WorkingDirectory` 不存在 | 检查路径 |
| 服务反复重启，日志里有 `ModuleNotFoundError` 或 `FileNotFoundError` | 虚拟环境没装好依赖，或工作目录里缺文件 | 激活虚拟环境 `pip install -r requirements.txt`；检查 `model/lexicon.json` |
| `Address already in use` | 第 6 章用 `python app.py` 启动的程序还在占着 8000 端口 | 找到那个终端按 `Ctrl+C`，或 `pkill -f "python app.py"` |

**思考与练习**

1. `Restart=on-failure` 和 `enable` 分别解决了情景导入里的哪个问题？
2. 为什么 `User=` 不写 root？

**实验报告要求**：提交记录表和修改后的单元文件，附 `systemctl status xinghuo` 截图。

### 实验 7-3 ☆ 每天自动备份 { #7-3 }

**实验目的**

1. 会用 `crontab -e`、`-l` 设置和查看定时任务；
2. 会写 cron 时间表达式，能把输出和报错保存到日志；
3. 会用 `journalctl -u cron` 确认任务是否执行。

**实验环境**：Ubuntu 24.04。

**实验数据**：`labs/ch07/backup.sh`；要备份的 `~/xinghuo/data`（第 3 章整理好的数据目录）。

**实验步骤**

第一档 · 跑通：

1. **准备脚本和备份目录。**

    ```bash
    cp 随书源码/labs/ch07/backup.sh ~/backup.sh       # ← 改这里：换成你的实际路径
    vim ~/backup.sh                                   # 把 SRC_DIR 里的 xiaoxu 改成你的用户名
    chmod +x ~/backup.sh
    sudo install -d -o $USER -g $USER /backup         # 建 /backup 并交给自己
    ~/backup.sh
    ls -l /backup
    ```

2. **先每分钟执行一次测试。** `crontab -e`，加一行：

    ```text
    * * * * * /home/xiaoxu/backup.sh >> /home/xiaoxu/backup.log 2>&1
    ```

    （把 `xiaoxu` 换成你的用户名。）等两分钟，`cat ~/backup.log` 应该有两条“备份完成”。
3. **改成每天凌晨 2 点。** 再次 `crontab -e`，把前五个字段改成 `0 2 * * *`，`crontab -l` 确认。

第二档 · 改一改：

1. 写出下面要求的表达式，并用 [crontab 翻译器](../../sims/cron-translator/index.md)验证：每周日凌晨 3 点半；工作日每天 12 点和 18 点；每 30 分钟。
2. 故意加一条使用相对路径的任务 `* * * * * backup.sh`（不重定向），一分钟后运行 `sudo journalctl -u cron -n 10`，找到 `CMD` 和 `No MTA installed` 那两行，说明发生了什么。测试后删掉这一行。

第三档 · 挑战（选做）：用 `touch -d "10 days ago" /backup/data-2026-10-01.tar.gz` 伪造一个旧备份，再手动运行 `~/backup.sh`，看它是否被删除；读懂脚本最后一行 `find` 命令的意思（第 3 章）。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 手动运行 backup.sh 的输出 | |
| 每分钟测试时 backup.log 的内容 | |
| 最终 `crontab -l` 的结果 | |
| 第二档 3 个表达式 | |
| 相对路径任务在 journalctl 中的记录 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| backup.log 一直是空的 | 时间还没到，或任务没保存 | `crontab -l` 确认；用 `sudo journalctl -u cron` 看是否执行 |
| `tar: /backup/...: Cannot open: Permission denied` | `/backup` 属于 root | 按第 1 步用 `install -d -o` 把目录交给自己 |
| `tar: data: Cannot stat: No such file or directory` | `SRC_DIR` 不对，或没有 data 目录 | 修改脚本里的 `SRC_DIR` |
| 选错了编辑器 | 第一次 `crontab -e` 时选了 nano | 运行 `select-editor` 重新选 |

**思考与练习**

1. 为什么测试 cron 任务时先用 `* * * * *`，确认没问题再改成真正的时间？
2. 如果服务器每天凌晨 2 点正好关机了，那天的备份会怎样？（提示：cron 只在到点时检查。）

**实验报告要求**：提交记录表，附 `ls -l /backup` 和 `cat ~/backup.log` 的截图。

## 本章小结

- **程序**是硬盘上的文件，**进程**是运行中的程序，用 **PID** 编号；父进程启动子进程，所有进程的根是 PID 1 的 **systemd**。
- 查看：`ps aux`、`ps -ef`（带 PPID）、`pgrep -a 名字`、`pstree -p`、`top`/`htop`（P、M 排序，q 退出）。状态：**R** 运行、**S** 睡眠、**D** 等硬盘、**T** 暂停、**Z** 僵尸。
- 前台与后台：`命令 &` 后台运行，`Ctrl+Z` 暂停，`jobs` 列出，`bg` 后台继续，`fg` 回前台，`Ctrl+C` 中断。后台任务要重定向输出。
- **信号**：`kill PID` 发 SIGTERM（15，礼貌请走），`kill -9 PID` 发 SIGKILL（9，强制拖走），先 15 后 9；关闭终端发 SIGHUP。`pkill -f`、`killall` 按名字结束。`nohup 命令 > 日志 2>&1 &` 让任务在退出后继续。
- **systemd** 管理**服务**：`systemctl start/stop/restart/status/enable/disable`，`start` 管现在、`enable` 管开机；`journalctl -u 服务 -n/-f` 看日志。
- 自己的程序写成 `.service` **单元文件**放在 `/etc/systemd/system/`：`[Unit]`、`[Service]`（`User`、`WorkingDirectory`、`ExecStart` 绝对路径、`Restart=on-failure`）、`[Install]`（`WantedBy=multi-user.target`）；改后 `daemon-reload`。
- **cron**：五个字段**分 时 日 月 周**，`*`、`,`、`-`、`*/n`；`crontab -e/-l/-r`；命令写绝对路径、输出重定向到日志、`%` 写成 `\%`。
- 开机过程：BIOS/UEFI → GRUB → 内核 → systemd → 各项服务 → 登录。

```mermaid
mindmap
  root((第 7 章<br/>进程 服务 定时))
    进程
      程序与进程
      PID PPID
      pstree
      状态 R S D T Z
    查看
      ps aux
      ps -ef
      pgrep -a
      top htop
    前台后台
      命令 &
      Ctrl+Z jobs
      bg fg
      nohup
    信号
      kill 15 礼貌
      kill -9 强制
      Ctrl+C 2
      SIGHUP 1
    服务
      systemd PID 1
      systemctl start enable
      journalctl -u
      service 文件
    cron
      分 时 日 月 周
      crontab -e -l
      绝对路径 重定向
    启动
      BIOS GRUB
      内核 systemd
```

**下一章预告**

情感分析应用 7×24 小时在线了。可是服务器不会永远健康：硬盘会被日志和模型文件塞满，内存可能被某个程序吃光，系统会莫名变慢。下一章学习**磁盘、文件系统与系统监控**：用 `df`、`du` 找出谁占了空间，给服务器加一块新硬盘并挂载，用 `free`、`uptime`、`vmstat` 判断系统为什么变慢，再用 `nvidia-smi` 看 GPU 的使用情况。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref7-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref7-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第 10 章“进程”讲 ps、top、jobs、fg、bg、kill 和信号，与 7.2～7.4 节对应。</span>
- <span id="ref7-2"></span>[2] 鸟哥. 鸟哥的 Linux 私房菜：基础学习篇[M]. 4 版. 北京: 人民邮电出版社, 2018.
    <span class="ref-note">第 15 章讲例行性工作调度（cron、at），第 16 章讲进程管理，第 17 章讲 systemd 服务管理，内容更深入。</span>

**官方文档**

- <span id="ref7-3"></span>[3] systemd 项目. systemd.service — Service unit configuration[EB/OL]. [2026-11-01]. <https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html>.
    <span class="ref-note">`.service` 文件中 `ExecStart`、`User`、`Restart` 等选项的权威说明，对应 7.5.4 节。</span>
- <span id="ref7-4"></span>[4] systemd 项目. systemd.exec — Execution environment configuration[EB/OL]. [2026-11-01]. <https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html>.
    <span class="ref-note">其中“Process Exit Codes”一节列出了 200/CHDIR、203/EXEC、217/USER 等退出码的含义，对应 7.8 节。</span>
- <span id="ref7-5"></span>[5] KERRISK M. signal(7) — Linux manual page[EB/OL]. [2026-11-01]. <https://man7.org/linux/man-pages/man7/signal.7.html>.
    <span class="ref-note">Linux 信号的编号、默认动作的完整列表，对应 7.4.1 节。</span>
- <span id="ref7-6"></span>[6] Ubuntu Manpage Repository. crontab(5)[EB/OL]. [2026-11-01]. <https://manpages.ubuntu.com/manpages/noble/man5/crontab.5.html>.
    <span class="ref-note">crontab 时间字段的写法，以及“% 表示换行，要用 \% 转义”、“日和周同时限定时满足任一即可”的说明，对应 7.6 节。</span>
- <span id="ref7-7"></span>[7] Microsoft. Use systemd to manage Linux services with WSL[EB/OL]. [2026-11-01]. <https://learn.microsoft.com/windows/wsl/systemd>.
    <span class="ref-note">在 WSL 中启用 systemd 的官方说明，对应 7.7 节的提示框。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="C" markdown>

**1.** Ubuntu 系统中 PID 为 1 的进程是（　　）。

- A. bash
- B. init.d
- C. systemd
- D. cron

</div>

??? tip "答案与解析"
    **答案：C**

    systemd 是内核启动的第一个进程，PID 为 1，是所有进程的根，负责启动和管理服务。

    考查：PID 1 · 认知层次：记忆 · [回看 7.1](#71)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**2.** `kill 1234` 默认向进程 1234 发送的信号是（　　）。

- A. SIGKILL（9）
- B. SIGTERM（15）
- C. SIGINT（2）
- D. SIGHUP（1）

</div>

??? tip "答案与解析"
    **答案：B**

    `kill` 不带参数时发送 SIGTERM，请求进程结束，程序可以先保存数据；`kill -9` 才发送 SIGKILL。

    考查：kill 与信号 · 认知层次：记忆 · [回看 7.4.1](#741)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**3.** 在 `ps aux` 的输出中，某进程的 STAT 列为 `T`，表示该进程（　　）。

- A. 正在运行
- B. 在睡眠，等待事件
- C. 是僵尸进程
- D. 被暂停了

</div>

??? tip "答案与解析"
    **答案：D**

    T 表示 Stopped（暂停），比如前台进程被 Ctrl+Z 暂停后。R 运行，S 睡眠，Z 僵尸。

    考查：进程状态 · 认知层次：记忆 · [回看 7.2.3](#723)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**4.** 前台运行的程序被 `Ctrl+Z` 暂停后，要让它在后台继续运行，应使用（　　）。

- A. `bg`
- B. `fg`
- C. `jobs`
- D. `nohup`

</div>

??? tip "答案与解析"
    **答案：A**

    `bg` 让暂停的作业在后台继续；`fg` 调回前台；`jobs` 只是列出作业。

    考查：前台与后台 · 认知层次：应用 · [回看 7.3](#73)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**5.** 要让 nginx 服务开机自动启动，应使用（　　）。

- A. `sudo systemctl start nginx`
- B. `sudo systemctl restart nginx`
- C. `sudo systemctl enable nginx`
- D. `sudo systemctl status nginx`

</div>

??? tip "答案与解析"
    **答案：C**

    `enable` 设置开机自启（在 `multi-user.target.wants` 中建软链接）；`start` 只是现在启动，重启后不会自动运行。

    考查：start 与 enable · 认知层次：理解 · [回看 7.5.2](#752)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**6.** 只查看 xinghuo 服务最近 20 行日志的命令是（　　）。

- A. `sudo systemctl log xinghuo 20`
- B. `sudo journalctl -u xinghuo -n 20`
- C. `sudo tail -20 xinghuo`
- D. `sudo journalctl -f 20 xinghuo`

</div>

??? tip "答案与解析"
    **答案：B**

    `journalctl -u 服务名` 只看这个服务的日志，`-n 20` 显示最后 20 行；`-f` 是实时跟踪。

    考查：journalctl · 认知层次：应用 · [回看 7.5.3](#753)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**7.** 修改了 `/etc/systemd/system/xinghuo.service` 之后，在重启服务之前必须先运行（　　）。

- A. `sudo systemctl enable xinghuo`
- B. `sudo reboot`
- C. `sudo systemctl reload xinghuo`
- D. `sudo systemctl daemon-reload`

</div>

??? tip "答案与解析"
    **答案：D**

    `daemon-reload` 让 systemd 重新读取单元文件；`systemctl reload xinghuo` 是让服务本身重新加载它自己的配置，两者不同。

    考查：单元文件 · 认知层次：理解 · [回看 7.5.4](#754)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**8.** crontab 中 `30 8 * * 1` 表示（　　）。

- A. 每周一 8:30 执行
- B. 每月 1 号 8:30 执行
- C. 每天 8 点到 30 点执行
- D. 每 30 分钟执行一次

</div>

??? tip "答案与解析"
    **答案：A**

    五个字段依次是分、时、日、月、周：第 30 分、8 点、每天、每月、星期一。

    考查：cron 表达式 · 认知层次：应用 · [回看 7.6.1](#761)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**9.** 想每天凌晨 2 点执行一次备份，小许写成了 `* 2 * * * /home/xiaoxu/backup.sh`，结果是（　　）。

- A. 每天 2:00 执行一次，没问题
- B. 每 2 分钟执行一次
- C. 每天 2:00 到 2:59 每分钟执行一次，共 60 次
- D. 语法错误，不会执行

</div>

??? tip "答案与解析"
    **答案：C**

    分钟字段写 `*` 表示每一分钟。正确写法是 `0 2 * * *`。

    考查：cron 表达式 · 认知层次：分析 · [回看 7.6.1](#761)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** 下列方法中，可以找到名为 train_sim.py 的 Python 进程 PID 的有（　　）。

- A. `pgrep -af train_sim`
- B. `ps aux | grep train_sim`
- C. `jobs -l`（在另一个终端中运行）
- D. `ps -ef | grep train_sim`

</div>

??? tip "答案与解析"
    **答案：ABD**

    `jobs` 只列出当前终端启动的作业，在别的终端里看不到。`pgrep -f` 匹配完整命令行，`-a` 显示命令。

    考查：查看进程 · 认知层次：应用 · [回看 7.2.1](#721)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**11.** 关于 `kill -9`，下列说法正确的有（　　）。

- A. 发送 SIGKILL 信号
- B. 程序可以捕获它，先保存数据再退出
- C. 应在 `kill` 不起作用时才使用
- D. 普通用户不能用它结束别人的进程

</div>

??? tip "答案与解析"
    **答案：ACD**

    SIGKILL 不能被程序捕获或忽略，程序没有机会保存数据，所以要先用 `kill`（SIGTERM）。结束别人的进程需要 sudo。

    考查：信号 · 认知层次：理解 · [回看 7.4.1](#741)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABC" markdown>

**12.** 下面单元文件的写法中，正确的有（　　）。

- A. `ExecStart=/home/xiaoxu/xinghuo/venv/bin/gunicorn -w 2 -b 127.0.0.1:8000 app:app`
- B. `Restart=on-failure`
- C. `WantedBy=multi-user.target` 写在 `[Install]` 段
- D. `ExecStart=gunicorn app:app`，systemd 会自动激活虚拟环境

</div>

??? tip "答案与解析"
    **答案：ABC**

    `ExecStart` 应写绝对路径；systemd 不会“激活”虚拟环境，直接写虚拟环境里程序的完整路径即可。

    考查：单元文件 · 认知层次：应用 · [回看 7.5.4](#754)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BCD" markdown>

**13.** 一条在终端里能正常运行的命令，放进 crontab 后没有效果，可能的原因有（　　）。

- A. cron 服务每小时才检查一次
- B. 命令中使用了相对路径
- C. 命令中有没转义的 `%`
- D. 输出和报错没有重定向，被丢弃了，所以看不到报错

</div>

??? tip "答案与解析"
    **答案：BCD**

    cron 每分钟检查一次。它的工作目录是家目录、PATH 很短，所以要写绝对路径；`%` 要写成 `\%`；没有邮件程序时输出会被丢弃。

    考查：cron 的坑 · 认知层次：分析 · [回看 7.6.3](#763)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** `sudo systemctl start nginx` 之后，服务器重启时 nginx 一定会自动启动。

</div>

??? tip "答案与解析"
    **答案：×**

    `start` 只管现在；开机是否自动启动由 `enable` 决定。

    考查：start 与 enable · 认知层次：理解 · [回看 7.5.2](#752)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** 用 `nohup python3 train.py > train.log 2>&1 &` 启动的训练任务，关掉终端后仍会继续运行。

</div>

??? tip "答案与解析"
    **答案：√**

    nohup 让程序忽略关闭终端时发出的 SIGHUP 信号。

    考查：nohup · 认知层次：理解 · [回看 7.4.3](#743)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** crontab 中星期字段的 0 表示星期一。

</div>

??? tip "答案与解析"
    **答案：×**

    0 和 7 都表示星期日，1 是星期一。

    考查：cron 表达式 · 认知层次：记忆 · [回看 7.6.1](#761)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** 在 `top` 中，一个进程的 `%CPU` 可以超过 100%。

</div>

??? tip "答案与解析"
    **答案：√**

    多核 CPU 上，一个进程同时用多个核心时，`%CPU` 是各核心之和，比如用满 2 个核心显示 200%。

    考查：top · 认知层次：理解 · [回看 7.2.2](#722)
    { .quiz-meta }

**四、简答题**

**18.** 小许运行 `systemctl status xinghuo`，看到 `Active: activating (auto-restart) (Result: exit-code)` 和 `(code=exited, status=203/EXEC)`。说明这是什么情况，应该怎样排查。

??? tip "答案与解析"
    **参考答案：** 服务启动失败，systemd 正在按 `Restart=on-failure` 不断尝试重启。`203/EXEC` 表示 systemd 无法执行 `ExecStart` 指定的程序：路径写错、文件不存在或没有执行权限。排查：`cat /etc/systemd/system/xinghuo.service` 看 `ExecStart`，用 `ls -l` 检查那个路径是否存在（比如是不是把 `venv` 写成了 `env`）；改正后 `sudo systemctl daemon-reload`，再 `sudo systemctl restart xinghuo`，用 `systemctl status` 和 `sudo journalctl -u xinghuo -n 20` 确认。

    考查：服务故障排查 · 认知层次：分析 · [回看 7.5.4](#754)
    { .quiz-meta }

**19.** 写出满足下列要求的 crontab 行：① 每天凌晨 1 点 30 分运行 `/opt/scripts/clean.sh`，输出和报错都追加到 `/var/log/clean.log`；② 工作日每 15 分钟运行一次 `/opt/scripts/check.sh`。

??? tip "答案与解析"
    **参考答案：** ① `30 1 * * * /opt/scripts/clean.sh >> /var/log/clean.log 2>&1`；② `*/15 * * * 1-5 /opt/scripts/check.sh`。注意分在前、时在后；`2>&1` 把报错也写进日志；①写 `/var/log` 需要 root 的 crontab（`sudo crontab -e`）或事先给好写权限。

    考查：cron 表达式 · 认知层次：应用 · [回看 7.6](#76)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成并写出命令：① 在后台运行 `sleep 600`，用两种方法查出它的 PID；② 把它调到前台再暂停，然后让它在后台继续；③ 用 SIGTERM 结束它；④ 查看 cron 服务是否在运行、是否开机自启；⑤ 添加一个每 5 分钟把当前时间追加到 `~/time.log` 的定时任务，并查看。

??? tip "答案与解析"
    **参考做法：** ① `sleep 600 &`，Shell 会显示 PID；`pgrep -a sleep` 或 `ps aux | grep sleep`；② `fg`，按 `Ctrl+Z`，`bg`；③ `kill PID`（或 `kill %1`），`jobs` 确认已结束；④ `systemctl status cron`（或 `systemctl is-active cron`、`systemctl is-enabled cron`）；⑤ `crontab -e` 加一行 `*/5 * * * * date >> /home/你的用户名/time.log`，`crontab -l` 查看，过 5 分钟 `cat ~/time.log` 验证。

    考查：进程与 cron 综合 · 认知层次：应用 · [回看实验 7-1](#7-1)
    { .quiz-meta }
