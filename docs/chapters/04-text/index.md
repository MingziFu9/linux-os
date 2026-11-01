---
title: 第 4 章 文本查看、编辑与处理
description: 用 nano 和 vim 编辑配置文件，掌握输入输出重定向和管道，用 grep、sort、uniq、cut、tr、wc 组合分析日志，入门正则表达式和 sed、awk 的最常用写法
---

# 第 4 章 文本查看、编辑与处理

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 本章 3 个实验安排在课后完成（★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **会用** `nano` 和 `vim` 打开、修改、保存配置文件，**说出** vim 三种模式及切换方法（应用）；
2. **解释**标准输入、标准输出、标准错误，**会用** `>`、`>>`、`<`、`2>`、`2>&1` 和 `/dev/null`（理解、应用）；
3. **会用**管道 `|` 把 `grep`、`sort`、`uniq`、`cut`、`tr`、`wc` 组合起来分析日志（应用）；
4. **读懂**由 `^`、`$`、`.`、`*`、`[ ]` 组成的简单正则表达式（理解）；
5. **会用** `sed` 做批量替换、**会用** `awk` 取出指定的列（应用）。

!!! info "先修要求"
    学完第 3 章，会用 `cat`、`head`、`tail`、`less` 查看文件。本章的数据在随书源码 `labs/ch04/` 目录里：`access.log`（网站访问日志，5000 行）、`train.log`（模型训练日志）、`app.conf`（应用配置文件）和 `conf/`（三个配置文件）。把整个 `ch04` 目录复制到家目录下就可以跟着做。

??? abstract "本章概念清单（9 个，点击查看定义和例子）"
    1. [vim](../../appendix/glossary.md#g-vim)
    2. [标准输入](../../appendix/glossary.md#g-标准输入)
    3. [标准输出](../../appendix/glossary.md#g-标准输出)
    4. [标准错误](../../appendix/glossary.md#g-标准错误)
    5. [重定向](../../appendix/glossary.md#g-重定向)
    6. [管道](../../appendix/glossary.md#g-管道)
    7. [正则表达式](../../appendix/glossary.md#g-正则表达式)
    8. [sed](../../appendix/glossary.md#g-sed)
    9. [awk](../../appendix/glossary.md#g-awk)

## 情景导入

星期一下午，方组长在群里发了一张截图：情感分析网页在两点多的时候一直报“服务器内部错误”，好几个用户来反馈。“小许，查一下日志，看看从几点开始出错、出了多少次、影响了哪些用户。”

小许打开网站的访问日志 `access.log`，用 `wc -l` 一数，5000 行。他用 `less` 翻了几页就头昏眼花：每一行都是一长串 IP、时间、网址和数字。照这样一行行看，看到下班也找不完。

老马看了看说：“Linux 里处理文本的工具，就是为这种事准备的。`grep` 帮你挑出要的行，`cut` 帮你剪出要的列，`sort` 和 `uniq` 帮你排序计数，再用管道把它们串起来，一行命令就出结果。对了，查完以后还要改一下应用的配置文件，你得学会用 vim。”

本章先学编辑器，再学重定向和管道，最后用一组文本处理小工具当“日志侦探”。

## 4.1 文本编辑器 { #41 }

Linux 的配置文件几乎都是纯文本。服务器上没有记事本，要在终端里编辑文件，就要用终端编辑器。最常用的两个是 `nano` 和 `vim`。

### 4.1.1 nano：最容易上手 { #411 }

`nano` 打开文件后就能直接打字，像记事本一样。屏幕最下面两行列出了常用快捷键，`^` 表示 ++ctrl++ 键：

```text
  GNU nano 7.2                       app.conf
# 星火情感分析应用 · 配置文件
# 以 # 开头的行是注释

[server]
host = 0.0.0.0
port = 8000
workers = 2

                               [ Read 15 lines ]
^G Help      ^O Write Out ^W Where Is  ^K Cut       ^T Execute   ^C Location
^X Exit      ^R Read File ^\ Replace   ^U Paste     ^J Justify   ^/ Go To Line
```

最常用的三个：++ctrl+o++ 保存（Write Out，按完再按回车确认文件名），++ctrl+x++ 退出，++ctrl+w++ 查找。Ubuntu 默认就装了 nano，第一次改配置文件，用它最不容易出错。

### 4.1.2 vim 的三种模式 { #412 }

[**vim**](../../appendix/glossary.md#g-vim "Linux 服务器上最常用的终端文本编辑器，分普通模式、插入模式和命令行模式"){ .term } 是 Unix 时代 vi 编辑器的增强版，几乎每台 Linux 服务器都有它（openEuler 最小安装里也有 vi）。vim 功能强大，但第一次用的人常常“打不了字”“退不出来”，原因是它有几种**模式**，同一个按键在不同模式下作用不同：

| 模式 | 作用 | 怎样进入 | 屏幕最下面显示 |
|---|---|---|---|
| **普通模式** | 移动光标、删除、复制、粘贴；按键都是命令 | 打开文件时就在这个模式；其他模式按 ++esc++ 回来 | 文件名、行数，或者空白 |
| **插入模式** | 输入文字，和记事本一样 | 普通模式下按 `i`、`a`、`o` | `-- INSERT --` |
| **命令行模式** | 保存、退出、查找替换等 | 普通模式下按 `:`（或 `/` 查找） | `:` 和你输入的命令 |

记住一句话：**普通模式是“大本营”**，进入别的模式做完事，都按 ++esc++ 回到普通模式。不知道自己在哪个模式时，就先按 ++esc++。

用 vim 打开实验用的配置文件 `vim app.conf`，屏幕是这样的（编者在 Ubuntu 24.04 上的实际显示）：

```text
# 星火情感分析应用 · 配置文件
# 以 # 开头的行是注释

[server]
host = 0.0.0.0
port = 8000
workers = 2

[log]
path = /tmp/app.log
level = INFO

[model]
path = /home/xiaoxu/xinghuo/models/current_model/model.pkl
threshold = 0.5
~
~
"app.conf" 15L, 246B                                          1,1           All
```

行首的 `~` 表示文件已经结束；最下面一行显示文件名、15 行、246 字节，右边的 `1,1` 是光标所在的行和列。

### 4.1.3 最常用的按键 { #413 }

vim 的命令有几百个，日常改配置文件，下面这些就够了：

| 类别 | 按键 | 作用 |
|---|---|---|
| 进入插入模式 | `i` / `a` | 在光标前 / 后开始输入 |
| | `o` / `O` | 在下面 / 上面新开一行开始输入 |
| 回到普通模式 | ++esc++ | 从任何模式回到普通模式 |
| 移动 | `h` `j` `k` `l` 或方向键 | 左、下、上、右 |
| | `0` / `$` | 行首 / 行尾 |
| | `gg` / `G` | 文件开头 / 文件末尾 |
| | `:行号` 回车 | 跳到指定行，如 `:10` |
| 删除和复制 | `x` | 删除光标处的一个字符 |
| | `dd` | 删除（剪切）当前行 |
| | `yy` / `p` | 复制当前行 / 粘贴到下一行 |
| | `u` | 撤销 |
| 查找 | `/关键词` 回车，`n` | 向下查找，`n` 找下一个 |
| 保存退出 | `:w` | 保存 |
| | `:q` | 退出（文件改过没保存时会被拒绝） |
| | `:wq` | 保存并退出 |
| | `:q!` | 不保存，强制退出 |
| 显示行号 | `:set nu` | 显示行号 |

把端口从 8000 改成 8080，一个完整的流程是：`/port` 回车（光标跳到 `port` 所在行）→ `$`（跳到行尾）→ `x` 删掉最后一个 `0` → `x` 再删一个 → 按 `i` 进入插入模式，输入 `80` → 按 ++esc++ → `:wq` 回车保存退出。熟练之后，你会发现在 vim 里几个按键就能完成鼠标要点好几下的事情。

!!! tip "退不出 vim 怎么办"
    这是全世界 vim 新手的共同经历。如果你改了文件再输入 `:q`，vim 会拒绝退出，最下面一行显示：

    ```text
    E37: No write since last change (add ! to override)
    ```

    意思是“上次修改后还没保存（加 ! 可以强制）”。想保存就输入 `:wq`，不想要刚才的修改就输入 `:q!`。如果连 `:` 都打不出来，多半是还在插入模式，**先按 ++esc++**。

!!! warning "考点"
    vim 三种模式的名称、进入方法（`i`/`a`/`o`、++esc++、`:`），以及 `:w`、`:q`、`:wq`、`:q!`、`dd`、`yy`、`p`、`u`、`/` 的作用，是闭卷考试和 HCIA 的必考内容。

下面的动画是一个网页里的仿真 vim，打开的就是 `app.conf`。点一下黑色窗口，用键盘照着上面的流程改端口和日志路径，再保存退出。

<iframe class="sim-frame" src="../../sims/vim-modes/main.html" height="760" loading="lazy" title="vim 模式切换"></iframe>

动画：vim 模式切换。上方方框显示当前模式，最下面一行与真实 vim 一致。完成右侧三个任务后，会显示保存后的检查结果。
{ .sim-caption }

想系统练习，在 Ubuntu 里运行 `vimtutor`，这是 vim 自带的 30 分钟互动教程（英文，跟着做就能看懂）。

## 4.2 输入输出重定向 { #42 }

### 4.2.1 三个数据通道 { #421 }

每个命令运行时，都自动打开三个“数据通道”，分别有一个编号：

| 编号 | 名称 | 默认连到 | 例子 |
|---|---|---|---|
| 0 | [**标准输入**](../../appendix/glossary.md#g-标准输入 "命令读取数据的通道，编号 0，默认连接键盘"){ .term }（stdin） | 键盘 | 命令需要的输入数据 |
| 1 | [**标准输出**](../../appendix/glossary.md#g-标准输出 "命令输出正常结果的通道，编号 1，默认连接屏幕"){ .term }（stdout） | 屏幕 | `ls` 列出的文件名 |
| 2 | [**标准错误**](../../appendix/glossary.md#g-标准错误 "命令输出报错信息的通道，编号 2，默认连接屏幕"){ .term }（stderr） | 屏幕 | `No such file or directory` 这样的报错 |

正常结果和报错虽然都显示在屏幕上，其实走的是两条不同的通道。[**重定向**](../../appendix/glossary.md#g-重定向 "把命令的标准输入、输出或错误从键盘、屏幕改接到文件"){ .term }就是把这些通道从屏幕（或键盘）改接到文件上。

### 4.2.2 输出重定向：`>` 和 `>>` { #422 }

`>` 把标准输出写进文件，**文件原有的内容会被清空覆盖**；`>>` 把输出**追加**到文件末尾：

```text
xiaoxu@xinghuo:~/ch04$ echo "第一行" > note.txt
xiaoxu@xinghuo:~/ch04$ cat note.txt
第一行
xiaoxu@xinghuo:~/ch04$ echo "第二行" >> note.txt
xiaoxu@xinghuo:~/ch04$ cat note.txt
第一行
第二行
xiaoxu@xinghuo:~/ch04$ echo "覆盖了" > note.txt
xiaoxu@xinghuo:~/ch04$ cat note.txt
覆盖了
xiaoxu@xinghuo:~/ch04$ ls /etc > etc_list.txt
xiaoxu@xinghuo:~/ch04$ wc -l etc_list.txt
147 etc_list.txt
```

`ls /etc > etc_list.txt` 运行后屏幕上什么也不显示，因为输出都进了文件。文件不存在时会自动新建。

!!! danger "小心：`>` 会清空文件"
    `>` 不会提示，原来的内容直接没了。往配置文件里加一行一定要用 `>>`；写成 `>`，整个文件就只剩这一行（实验 2-3 提醒过 `~/.bashrc` 的例子）。

### 4.2.3 错误重定向：`2>` 和 `2>&1` { #423 }

`>` 只管标准输出（编号 1），报错照样显示在屏幕上。要把报错写进文件，用 `2>`：

```text
xiaoxu@xinghuo:~/ch04$ ls nothere > out.txt
ls: cannot access 'nothere': No such file or directory
xiaoxu@xinghuo:~/ch04$ cat out.txt
xiaoxu@xinghuo:~/ch04$ ls nothere 2> err.txt
xiaoxu@xinghuo:~/ch04$ cat err.txt
ls: cannot access 'nothere': No such file or directory
```

第一条命令的报错没有进 `out.txt`，`out.txt` 是空的；第二条把报错（2 号通道）写进了 `err.txt`，屏幕上就清净了。

想把正常输出和报错**都**写进同一个文件，用 `> 文件 2>&1`，意思是“标准输出写进文件，标准错误也送到标准输出去的地方”：

```text
xiaoxu@xinghuo:~/ch04$ ls note.txt nothere > all.txt 2>&1
xiaoxu@xinghuo:~/ch04$ cat all.txt
ls: cannot access 'nothere': No such file or directory
note.txt
```

`2>&1` 要写在 `> 文件` 的**后面**。bash 还有一个简写 `&> 文件`，效果相同。

### 4.2.4 黑洞 `/dev/null` 和输入重定向 `<` { #424 }

第 3 章说过，`/dev/null` 是一个“黑洞”，写进去的东西都会消失。不想看到某些报错时，就把它们扔进黑洞。第 3 章 `find /etc` 时满屏的 `Permission denied`，现在可以这样去掉：

```text
xiaoxu@xinghuo:~$ find /etc -name passwd 2>/dev/null
/etc/pam.d/passwd
/etc/passwd
```

`<` 是输入重定向：让命令从文件读取标准输入，而不是从键盘。对比一下：

```text
xiaoxu@xinghuo:~/ch04$ wc -l access.log
5000 access.log
xiaoxu@xinghuo:~/ch04$ wc -l < access.log
5000
```

第二种写法中，`wc` 不知道文件名，只是从标准输入读到了 5000 行，所以只显示数字。这在脚本里取数字时很方便。

!!! warning "考点"
    | 写法 | 含义 |
    |---|---|
    | `命令 > 文件` | 标准输出覆盖写入文件 |
    | `命令 >> 文件` | 标准输出追加到文件末尾 |
    | `命令 < 文件` | 从文件读取标准输入 |
    | `命令 2> 文件` | 标准错误写入文件 |
    | `命令 > 文件 2>&1` 或 `命令 &> 文件` | 标准输出和标准错误都写入文件 |
    | `命令 2>/dev/null` | 丢弃报错信息 |

## 4.3 管道：命令的流水线 { #43 }

[**管道**](../../appendix/glossary.md#g-管道 "用"){ .term }的符号是 `|`（键盘回车键上方，++shift+backslash++），它把**前一个命令的标准输出，直接接到后一个命令的标准输入**。就像工厂的流水线：原料从第一个工位进去，每个工位加工一下，交给下一个工位，最后一个工位出成品。

```text
xiaoxu@xinghuo:~/ch04$ ls /etc | wc -l
147
```

`ls /etc` 的输出没有显示在屏幕上，而是直接交给了 `wc -l` 去数行数。不用管道的话，要先 `ls /etc > 临时文件`，再 `wc -l 临时文件`，最后还要删除临时文件。

管道可以一直接下去，`命令1 | 命令2 | 命令3 | ……`。Linux 的设计思想之一就是：**每个小工具只做好一件事，再用管道把它们组合起来完成复杂的任务**。下一节的文本处理工具就是这样的“小工位”。

!!! tip "管道和重定向的区别"
    管道 `|` 的右边是**命令**，重定向 `>` 的右边是**文件**。写成 `ls > wc` 不会报错，但会生成一个叫 `wc` 的文件，这是新手常犯的错。

## 4.4 文本处理小工具 { #44 }

### 4.4.1 `grep`：按关键词挑出行 { #441 }

`grep` 在文本中查找含有指定内容的行，格式是 `grep [选项] 关键词 [文件]`。先认识一下访问日志的一行：

```text
223.104.101.189 - - [01/Nov/2026:14:05:50 +0800] "POST /api/predict HTTP/1.1" 500 182 "-" "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_6) Safari/605.1.15"
```

用空格分开数，依次是：① 访客 IP，②③ 两个占位的 `-`，④⑤ 时间，⑥⑦⑧ 请求方法、路径、协议，⑨ **状态码**（200 成功，304 未修改，404 页面不存在，500 服务器内部错误），⑩ 返回的字节数，最后是来源页面和浏览器信息。这是 Nginx 默认的日志格式<sup class="cite">[[5]](#ref4-5)</sup>。

找出所有 500 错误，只看前三条：

```text
xiaoxu@xinghuo:~/ch04$ grep " 500 " access.log | head -3
223.104.101.189 - - [01/Nov/2026:14:05:50 +0800] "POST /api/predict HTTP/1.1" 500 182 "-" "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_6) Safari/605.1.15"
36.112.87.163 - - [01/Nov/2026:14:06:30 +0800] "POST /api/predict HTTP/1.1" 500 182 "-" "python-requests/2.32.3"
114.86.10.20 - - [01/Nov/2026:14:06:58 +0800] "POST /api/predict HTTP/1.1" 500 182 "-" "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_6) Safari/605.1.15"
```

关键词 `" 500 "` 两边加了空格，避免匹配到时间、字节数里碰巧出现的“500”（在本书的数据里不加空格结果也一样，但在真实日志里很可能出错）。关键词含空格时一定要加引号。`grep` 的常用选项：

| 选项 | 作用 | 例子 |
|---|---|---|
| `-c` | 只显示匹配的行数（count） | `grep -c " 500 " access.log` 显示 `53` |
| `-n` | 显示行号 | `grep -n WARNING train.log` |
| `-i` | 不区分大小写（ignore case） | `grep -i warning train.log` |
| `-v` | 反向，显示**不**匹配的行 | `grep -v "^#" app.conf` 去掉注释行 |
| `-r` | 递归搜索目录下的所有文件 | `grep -r "192.168.1.10" conf` |
| `-l` | 只显示含有匹配的文件名 | `grep -rl "192.168.1.10" conf` |

```text
xiaoxu@xinghuo:~/ch04$ grep -c " 500 " access.log
53
xiaoxu@xinghuo:~/ch04$ grep -n WARNING train.log
33:2026-11-01 10:11:56 WARNING GPU 显存使用 92%，接近上限
xiaoxu@xinghuo:~/ch04$ grep -r "192.168.1.10" conf
conf/api.conf:upstream = http://192.168.1.10:8000
conf/db.conf:host = 192.168.1.10
conf/cache.conf:redis = 192.168.1.10:6379
conf/cache.conf:# 旧地址 192.168.1.10 将于 11 月停用
```

`grep -r` 的结果前面带着文件名，一眼就能看出旧地址出现在哪些配置文件里——实验 4-3 要把它们都换掉。

### 4.4.2 `cut`：剪出指定的列 { #442 }

`cut -d 分隔符 -f 列号` 按分隔符把每行切开，只留下指定的列（field）。取出访问日志的第 1 列（IP）：

```text
xiaoxu@xinghuo:~/ch04$ cut -d " " -f 1 access.log | head -3
223.104.17.33
223.104.122.228
114.86.10.20
```

`-f` 可以写多列，如 `-f 1,9` 取第 1 和第 9 列，`-f 2-4` 取第 2 到第 4 列。

### 4.4.3 `sort` 和 `uniq`：排序与去重计数 { #443 }

`sort` 按行排序，常用选项：`-n` 按数字大小排（不加则按字符排），`-r` 倒序，`-u` 排序后去掉重复行。看看按字符排和按数字排的区别：

```text
xiaoxu@xinghuo:~$ printf "3\n10\n2\n" | sort
10
2
3
xiaoxu@xinghuo:~$ printf "3\n10\n2\n" | sort -n
2
3
10
```

按字符排时，“10”的第一个字符“1”比“2”小，所以排在最前面。比较数字一定要加 `-n`。

`uniq` 把**相邻**的重复行合并成一行，`-c` 在前面加上重复的次数。注意“相邻”两个字：重复的行如果不挨在一起，`uniq` 就合并不了，所以 `uniq` 前面几乎总要先 `sort`。

### 4.4.4 `tr` 和 `wc` { #444 }

`tr` 按字符替换或删除，`wc` 计数（第 3 章学过）：

```text
xiaoxu@xinghuo:~$ echo "Hello Linux" | tr a-z A-Z
HELLO LINUX
xiaoxu@xinghuo:~$ echo "a   b    c" | tr -s " "
a b c
```

`tr a-z A-Z` 把小写字母换成大写；`tr -s " "` 把连续的多个空格压缩成一个（squeeze），常用在 `cut` 之前整理格式；`tr -d` 删除指定的字符。

### 4.4.5 经典组合：统计访问最多的 IP { #445 }

把上面的工具用管道串起来，就是运维人员最常用的一条“万能统计命令”：

```text
xiaoxu@xinghuo:~/ch04$ cut -d " " -f 1 access.log | sort | uniq -c | sort -rn | head -5
    594 114.86.10.20
    493 223.104.17.33
    380 36.112.24.46
    374 114.86.31.59
    304 223.104.38.72
```

逐个工位看：`cut` 剪出 IP → `sort` 让相同 IP 挨在一起 → `uniq -c` 合并并计数 → `sort -rn` 按次数从大到小排 → `head -5` 取前五名。把第一步换成别的列，同样的套路可以统计任何东西。比如统计各种状态码出现的次数：

```text
xiaoxu@xinghuo:~/ch04$ cut -d " " -f 9 access.log | sort | uniq -c | sort -rn
   4515 200
    251 404
    181 304
     53 500
```

再比如先用 `grep` 挑出 404 的行，看看哪些页面不存在：

```text
xiaoxu@xinghuo:~/ch04$ grep " 404 " access.log | cut -d " " -f 7 | sort | uniq -c | sort -rn | head -5
     51 /hsitory
     40 /static/old.js
     20 /wp-login.php
     20 /shell.php
     20 /phpmyadmin/
```

`/hsitory` 是用户把 history 拼错了；`/static/old.js` 是网页还在引用一个已经删除的旧文件；`/wp-login.php`、`/shell.php`、`/phpmyadmin/` 这些网站根本没有的页面，是有人在扫描漏洞（实验 4-2 会找出是谁）。

下面的动画把这条流水线一步步拆开，可以看到每个工位的输入和输出。

<iframe class="sim-frame" src="../../sims/pipeline/main.html" height="680" loading="lazy" title="管道流水线"></iframe>

动画：管道流水线。选一个问题，点“下一步”，看日志经过每个命令后变成什么样、行数怎样变化。
{ .sim-caption }

回到方组长的问题：500 错误集中在什么时候？时间在第 4 列，形如 `[01/Nov/2026:14:05:50`，再用冒号切一次，第 2 段就是小时：

```text
xiaoxu@xinghuo:~/ch04$ grep " 500 " access.log | cut -d " " -f 4 | cut -d : -f 2,3 | uniq -c | head -5
      1 14:05
      3 14:06
      2 14:07
      2 14:09
      2 14:11
xiaoxu@xinghuo:~/ch04$ grep " 500 " access.log | cut -d : -f 2 | uniq -c
     53 14
```

53 次 500 错误全部发生在 14 点。再看第一条和最后一条，就知道出错的时间段是 14:05:50 到 14:39:26，而且全部是 `/api/predict`（预测接口）出的错。小许把这个结果发给方组长，组长立刻想起来：两点多有人替换过模型文件。

## 4.5 正则表达式入门 { #45 }

到目前为止，`grep` 用的都是固定的关键词。如果要找“以 # 开头的行”“以‘条’结尾的行”，就需要[**正则表达式**](../../appendix/glossary.md#g-正则表达式 "描述文本模式的规则，用 ^ $ . * [ ] 等符号表示行首、行尾、任意字符等"){ .term }：一种描述文本“长什么样”的模式。正则表达式内容很多，日常运维先掌握五个符号就够用：

| 符号 | 含义 | 例子 | 能匹配 |
|---|---|---|---|
| `^` | 行首 | `^#` | 以 `#` 开头的行（注释行） |
| `$` | 行尾 | `条$` | 以“条”结尾的行 |
| `.` | 任意一个字符 | `l..k` | `look`、`link` |
| `*` | 前一个字符重复 0 次或多次 | `ab*c` | `ac`、`abc`、`abbbc` |
| `[ ]` | 方括号中的任意一个字符 | `[0-3]` | `0`、`1`、`2`、`3` |

`.*` 组合起来表示“任意长度的任意字符”。`^$` 表示“行首紧接着行尾”，也就是空行。

!!! warning "正则表达式和通配符不一样"
    第 3 章的通配符用于**文件名**，由 bash 处理，`*` 本身就表示“任意多个字符”；正则表达式用于**文件内容**，由 `grep`、`sed`、`awk` 处理，`*` 表示“前一个字符重复”，“任意多个字符”要写成 `.*`。正则表达式写在命令里时最好加引号，避免被 bash 当成通配符先展开。

几个实用的例子：

```text
xiaoxu@xinghuo:~/ch04$ grep "^#" app.conf
# 星火情感分析应用 · 配置文件
# 以 # 开头的行是注释
xiaoxu@xinghuo:~/ch04$ grep -v "^#" app.conf | grep -v "^$"
[server]
host = 0.0.0.0
port = 8000
workers = 2
[log]
path = /tmp/app.log
level = INFO
[model]
path = /home/xiaoxu/xinghuo/models/current_model/model.pkl
threshold = 0.5
xiaoxu@xinghuo:~/ch04$ grep "条$" train.log
2026-11-01 10:00:00 INFO 加载数据 reviews_2026.csv，共 19000 条
2026-11-01 10:00:02 INFO 训练集 15200 条，验证集 3800 条
xiaoxu@xinghuo:~/ch04$ grep "acc 0\.9" train.log
2026-11-01 10:16:08 INFO epoch 8/10 done val_loss 0.2735 val_acc 0.9000
2026-11-01 10:18:08 INFO epoch 9/10 done val_loss 0.2566 val_acc 0.9260
2026-11-01 10:20:08 INFO epoch 10/10 done val_loss 0.2441 val_acc 0.9220
2026-11-01 10:20:13 INFO 训练完成，最好的模型在第 9 轮（val_acc 0.9260），已保存到 models/v2/model.pkl
```

第二条命令“去掉注释行，再去掉空行”，是查看配置文件真正生效内容的常用写法。第四条中，`\.` 表示真正的点号：点号在正则表达式里是“任意字符”，前面加反斜杠 `\` 才表示它本身。

## 4.6 sed 和 awk 初见 { #46 }

`sed` 和 `awk` 都是功能完整的文本处理“语言”，可以写一整本书。本节只学各自最常用的两三种写法。

### 4.6.1 sed：批量替换 { #461 }

[**sed**](../../appendix/glossary.md#g-sed "流编辑器，逐行处理文本，最常用于批量查找替换"){ .term }（stream editor，流编辑器）最常用的是替换命令 `s/旧内容/新内容/`：

```text
xiaoxu@xinghuo:~/ch04$ sed "s/8000/8080/" app.conf | grep port
port = 8080
xiaoxu@xinghuo:~/ch04$ grep port app.conf
port = 8000
```

`sed` 默认只把修改后的结果**显示在屏幕上，不改原文件**，所以第二条命令看到的文件还是 8000。这让我们可以先预览，确认无误再真正修改。

默认每一行只替换**第一个**匹配，末尾加 `g`（global）替换一行中的全部匹配：

```text
xiaoxu@xinghuo:~$ echo "a=192.168.1.10, b=192.168.1.10" | sed "s/192.168.1.10/10.0.0.20/"
a=10.0.0.20, b=192.168.1.10
xiaoxu@xinghuo:~$ echo "a=192.168.1.10, b=192.168.1.10" | sed "s/192.168.1.10/10.0.0.20/g"
a=10.0.0.20, b=10.0.0.20
```

真正修改文件要加 `-i`（in-place）选项。**强烈建议写成 `-i.bak`**，`sed` 会先把原文件备份成 `.bak` 再修改，改错了还能恢复：

```bash
sed -i.bak "s/192\.168\.1\.10/10.0.0.20/g" conf/*.conf
```

sed 的另外两个常用写法：`sed -n "5,7p" 文件` 只显示第 5～7 行（`-n` 不自动输出，`p` 打印）；`sed "/^#/d" 文件` 删除所有注释行后输出（`d` 删除）。

!!! danger "小心：`sed -i` 直接改文件"
    `sed -i` 不会提示，一条命令可能同时改掉几十个文件。先不加 `-i` 预览结果，确认无误再加 `-i.bak` 执行，改完用 `diff 原文件.bak 原文件` 检查改了哪里。

### 4.6.2 awk：按列处理 { #462 }

[**awk**](../../appendix/glossary.md#g-awk "按列处理文本的工具和语言，$1 表示第一列，$NF 表示最后一列"){ .term } 最擅长按列处理文本。它自动把每行按空白（空格或制表符）切成若干列，`$1` 是第 1 列，`$9` 是第 9 列，`$NF` 是最后一列，`$0` 是整行。最常用的写法是 `awk '{print 列, 列}'`：

```text
xiaoxu@xinghuo:~/ch04$ awk '{print $1, $9}' access.log | head -3
223.104.17.33 200
223.104.122.228 200
114.86.10.20 200
```

和 `cut` 相比，awk 不怕连续的多个空格（`cut -d " "` 遇到两个空格会多切出一个空列），还可以加条件。`awk '$9 == 500'` 只输出第 9 列等于 500 的行：

```text
xiaoxu@xinghuo:~/ch04$ awk '$9 == 500' access.log | wc -l
53
```

从训练日志里取出每轮结束时的轮次和准确率：

```text
xiaoxu@xinghuo:~/ch04$ grep done train.log | awk '{print $5, $10}' | tail -3
8/10 0.9000
9/10 0.9260
10/10 0.9220
```

`-F` 指定分隔符。配置文件里用“ = ”分隔，取出所有的配置项名：

```text
xiaoxu@xinghuo:~/ch04$ awk -F " = " '{print $1}' conf/db.conf
# 数据库连接
host
port
user
# 备用库
backup_host
```

注意 awk 的程序要用**单引号**括起来，否则 bash 会把 `$1` 当成自己的变量替换掉。

!!! note "openEuler 怎么做"
    本章的命令在 openEuler 上用法相同。openEuler 默认的 `awk` 是 GNU awk（gawk），Ubuntu 默认是 mawk，本章用到的写法两者结果一致。openEuler 最小安装可能只有 `vi` 没有 `vim`，用 `sudo dnf install vim` 安装；`nano` 也要用 `dnf` 安装。

!!! cert "证书考点 · HCIA-openEuler · 文本编辑与处理"
    vi/vim 的模式和常用命令、重定向和管道、`grep` 的常用选项、`sort`/`uniq`/`cut`/`wc` 的组合使用，属于“命令行基础”中的文本处理部分。详见[证书考点对照](../../certificate.md)。

## 4.7 本章常见问题对照 { #47 }

| 现象 | 原因 | 解决 |
|---|---|---|
| 在 vim 里按键没反应或乱跳，打不了字 | 在普通模式，按键被当成命令 | 按 `i` 进入插入模式 |
| `E37: No write since last change` | 文件改了没保存就 `:q` | `:wq` 保存退出，或 `:q!` 放弃修改 |
| 输入 `:wq` 却变成了文字 | 还在插入模式 | 先按 ++esc++ |
| 打开文件时提示 `Found a swap file` | 上次 vim 没有正常退出，留下了 `.swp` 交换文件 | 按 `R` 恢复或 `E` 直接编辑；确认无用后删除 `.文件名.swp` |
| `E212: Can't open file for writing` | 没有权限修改这个文件（如 `/etc` 下的文件） | `:q!` 退出，用 `sudo vim 文件` 重新打开（第 5 章） |
| 用 `>` 后文件里只剩一行 | `>` 会覆盖原内容 | 追加用 `>>`；用备份恢复 |
| `uniq -c` 计数不对，同一个 IP 出现好几次 | 没有先 `sort`，重复行不相邻 | 在 `uniq` 前加 `sort` |
| `sort` 后 10 排在 2 前面 | 按字符排序 | 加 `-n` |
| `cut` 取出的列是空的 | 分隔符不对，或有连续的空格 | 检查 `-d`；先用 `tr -s " "` 压缩空格，或改用 `awk` |
| `awk` 输出整行或空行 | 程序用了双引号，`$1` 被 bash 替换掉了 | 用单引号 `'{print $1}'` |

## 4.8 AI 与 Linux：盯着模型训练日志 { #48 }

训练一个模型往往要几个小时甚至几天，训练程序会不停地往日志文件里写每一步的损失值（loss）和准确率。运维和算法工程师每天都在用本章的工具“看训练”：

- **实时盯日志**：`tail -f train.log` 会一直等着，有新的一行写入就马上显示出来，按 ++ctrl+c++ 退出。下面是编者的演示：先显示最后 2 行，1 秒后训练程序写入了新的一行，立刻就出现了：

    ```text
    xiaoxu@xinghuo:~/ch04$ tail -n 2 -f train.log
    2026-11-01 10:20:08 INFO epoch 10/10 done val_loss 0.2441 val_acc 0.9220
    2026-11-01 10:20:13 INFO 训练完成，最好的模型在第 9 轮（val_acc 0.9260），已保存到 models/v2/model.pkl
    2026-11-01 10:20:20 INFO 开始导出 ONNX 模型
    ```

- **只看关心的行**：`tail -f train.log | grep --line-buffered done` 只显示每轮结束时的汇总行；`grep -i -E "error|warning" train.log` 找出所有错误和警告（`-E` 允许用 `|` 表示“或”）。
- **抽出损失值画曲线**：`grep step train.log | awk '{print $NF}' > loss.txt` 把每一步的损失值存成一列数字，再交给 Python 画图——这就是“把 Linux 工具和 Python 接起来”。
- **比较两次训练**：`diff <(grep done run1.log) <(grep done run2.log)` 可以逐行对比两次训练每轮的结果（`<( )` 的写法了解即可）。

训练程序在后台跑、关掉终端也不停（`nohup`），是第 7 章的内容。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 4-1 | ★ 必做 | 20 分钟 | 用 vim 改配置文件 |
    | 实验 4-2 | ★ 必做 | 25 分钟 | 日志侦探：用管道分析 5000 行访问日志 |
    | 实验 4-3 | ☆ 选做 | 15 分钟 | 用 sed 批量改写配置文件 |

    实验数据在随书源码 `labs/ch04/`，`access.log` 由同目录的 `gen_access_log.js` 用固定随机种子生成，每个人拿到的内容完全相同，所以书上的答案可以直接核对。运行结果是编者在 Ubuntu 24.04 上实际运行得到的。

### 实验 4-1 ★ 用 vim 改配置文件 { #4-1 }

**实验目的**

1. 熟悉 vim 三种模式的切换；
2. 会用 vim 查找、修改、保存和退出；
3. 会用 `cat`、`grep` 检查修改结果，会处理 E37 报错。

**实验环境**：Ubuntu 24.04；没有环境时先用 [vim 模式切换](../../sims/vim-modes/index.md)动画练习。

**实验数据**：`labs/ch04/app.conf`。

**实验步骤**

第一档 · 跑通：

1. **备份并打开文件。** 先复制一份，以后可以对照：

    ```bash
    cd ~/ch04
    cp app.conf app.conf.orig
    vim app.conf
    ```

2. **改端口。** 输入 `/port` 回车，光标跳到 `port = 8000`；按 `$` 到行尾，按两次 `x` 删掉 `00`，按 `a` 在光标后输入 `80`，按 ++esc++。这一行变成 `port = 8080`。
3. **改日志路径。** 输入 `/tmp` 回车，按 `dd` 删除这一行，按 `O`（大写）在上方新开一行，输入 `path = /home/xiaoxu/xinghuo/logs/app.log`（xiaoxu 换成你的用户名），按 ++esc++。
4. **保存退出。** 输入 `:wq` 回车。
5. **检查。**

    ```text
    xiaoxu@xinghuo:~/ch04$ grep -n "port\|path" app.conf
    6:port = 8080
    10:path = /home/xiaoxu/xinghuo/logs/app.log
    14:path = /home/xiaoxu/xinghuo/models/current_model/model.pkl
    ```

    （`\|` 表示“或”，同时查找 port 和 path。）

第二档 · 改一改：

1. 再次 `vim app.conf`，用 `:set nu` 显示行号，用 `:11` 跳到第 11 行，把 `level = INFO` 改成 `level = DEBUG`。
2. **故意制造一次 E37**：随便改一个字，输入 `:q`，记下最下面一行的报错；然后用 `:q!` 退出，用 `grep level app.conf` 确认刚才那个字没有被保存。
3. 用 `yy` 和 `p` 把 `workers = 2` 复制一行，再用 `u` 撤销。

第三档 · 挑战（选做）：用 `diff app.conf.orig app.conf` 比较修改前后的差异，读懂输出中 `<`、`>` 和 `6c6` 这样的标记；再运行 `vimtutor`，完成第 1 课。

**实验记录表**

| 项目 | 你的操作或结果 |
|---|---|
| 改端口用到的按键 | |
| 改日志路径用到的按键 | |
| `grep -n "port\|path" app.conf` 的结果 | |
| E37 报错的完整内容 | |
| `:q!` 后 `level` 一行的内容 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| 按 `/` 后什么也没出现 | 在插入模式，`/` 被输入成了文字 | 按 ++esc++，用 `u` 撤销刚才误输入的字 |
| `E486: Pattern not found: prot` | 查找的词拼错了 | 重新输入 `/port` |
| 屏幕最下面出现 `Found a swap file` | 上次 vim 异常退出 | 按 `E` 继续编辑，退出后删除 `.app.conf.swp` |
| 中文显示成乱码 | 终端编码问题 | 运行 `export LANG=C.UTF-8` 后重开 vim |

**思考与练习**

1. 为什么要在修改前 `cp app.conf app.conf.orig`？在服务器上改配置文件，你会养成什么习惯？
2. 用 nano 完成同样的修改，比较 nano 和 vim 各自的优点。

**实验报告要求**：提交记录表，附 `grep -n` 检查结果的截图。

### 实验 4-2 ★ 日志侦探 { #4-2 }

**实验目的**

1. 会用 `grep`、`cut`、`sort`、`uniq`、`head`、`wc` 组合成管道分析日志；
2. 会用重定向把分析结果保存成报告文件；
3. 能从数据中得出结论，回答实际问题。

**实验环境**：Ubuntu 24.04；或者[网页模拟终端](../../sims/terminal/index.md)的“日志侦探（实验 4-2）”场景（数据完全相同）。

**实验数据**：`labs/ch04/access.log`（5000 行）。

**实验步骤**

第一档 · 跑通：在 `~/ch04` 中逐个回答下面的问题，写出你的命令和结果。

1. 日志一共有多少行？
2. 有多少条 404？有多少条 500？
3. 访问最多的 5 个 IP 是哪些？各访问了多少次？
4. 500 错误集中在哪个小时？第一条和最后一条分别是几点几分？
5. 404 的请求中，哪些路径最多？

参考答案（编者的结果，你的应该完全相同）：1. 5000；2. 404 有 251 条，500 有 53 条；3. 见 4.4.5 节；4. 全部在 14 点，从 14:05:50 到 14:39:26；5. 见 4.4.5 节。

第二档 · 改一改：

1. 找出**发出 404 最多的 IP**（提示：先 `grep " 404 "`，再统计第 1 列）。编者的结果：

    ```text
    xiaoxu@xinghuo:~/ch04$ grep " 404 " access.log | cut -d " " -f 1 | sort | uniq -c | sort -rn | head -3
        160 45.155.205.233
         11 114.86.10.20
          7 223.104.17.33
    ```

    再用 `grep 45.155.205.233 access.log | head -5` 看看这个 IP 在什么时间、访问了什么页面，说说你的判断。

2. 统计一共有多少个**不同的** IP（提示：`sort -u` 或 `sort | uniq`，再 `wc -l`）。
3. 把第一档 5 个问题的命令和结果写进 `report.txt`：每个问题先用 `echo "问题 1：……" >> report.txt` 写一行标题，再用 `命令 >> report.txt` 追加结果。最后 `cat report.txt` 检查。

第三档 · 挑战（选做）：用 `awk` 改写第一档第 3 题（提示：`awk '{print $1}'`）；统计每个小时的访问量（提示：`cut -d : -f 2`），找出访问量最大的是哪个小时。

**实验记录表**

| 问题 | 你的命令 | 结果 |
|---|---|---|
| 1. 总行数 | | |
| 2. 404 和 500 的数量 | | |
| 3. 访问最多的 5 个 IP | | |
| 4. 500 错误的时间段 | | |
| 5. 404 最多的路径 | | |
| 发 404 最多的 IP 和你的判断 | | |
| 不同 IP 的个数 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `grep: /api/predict: No such file or directory` | 关键词 `POST /api/predict` 含空格却没加引号，被拆成了关键词和“文件名”两部分 | 关键词加引号：`grep "POST /api/predict" access.log` |
| 统计结果每个 IP 都是 1 次 | 少了第一个 `sort` | `cut … \| sort \| uniq -c` |
| `report.txt` 里只有最后一个问题 | 用了 `>`，每次都覆盖 | 改用 `>>` |

**思考与练习**

1. 第二档第 1 题中的 IP 在凌晨 3 点集中访问 `/wp-login.php`、`/.env` 等页面，你认为这是什么行为？第 9 章的防火墙可以怎样应对？
2. 如果日志有 1000 万行，用 `less` 一页页翻和用管道统计，各需要多长时间？由此说说“小工具 + 管道”的价值。

**实验报告要求**：提交记录表和 `report.txt`。

### 实验 4-3 ☆ 用 sed 批量改写配置文件 { #4-3 }

**实验目的**

1. 会用 `grep -r` 找出要修改的文件；
2. 会用 `sed` 先预览、再用 `-i.bak` 备份并批量替换；
3. 会用 `diff` 检查修改，会用备份恢复。

**实验环境**：Ubuntu 24.04。

**实验数据**：`labs/ch04/conf/` 下的 `api.conf`、`db.conf`、`cache.conf`。背景：数据库和缓存服务器从 `192.168.1.10` 迁移到了 `10.0.0.20`，所有配置文件里的旧地址都要换掉，但备用库 `192.168.1.11` 不能动。

**实验步骤**

第一档 · 跑通：

1. **复制一份练习用。** 不直接改原始数据：

    ```bash
    cd ~/ch04
    cp -r conf conf_test
    ```

2. **找出要改的地方。** `grep -rn "192.168.1.10" conf_test`，记下有几个文件、几处。
3. **预览替换结果。** 不加 `-i`，只看不改：

    ```bash
    sed "s/192\.168\.1\.10/10.0.0.20/g" conf_test/db.conf
    ```

    确认 `backup_host = 192.168.1.11` 没有被改。
4. **备份并修改。**

    ```bash
    sed -i.bak "s/192\.168\.1\.10/10.0.0.20/g" conf_test/*.conf
    ls conf_test
    ```

5. **检查。**

    ```text
    xiaoxu@xinghuo:~/ch04$ ls conf_test
    api.conf  api.conf.bak  cache.conf  cache.conf.bak  db.conf  db.conf.bak
    xiaoxu@xinghuo:~/ch04$ diff conf_test/db.conf.bak conf_test/db.conf
    2c2
    < host = 192.168.1.10
    ---
    > host = 10.0.0.20
    ```

    `2c2` 表示第 2 行被修改（change），`<` 是旧内容，`>` 是新内容。

第二档 · 改一改：

1. 对 `api.conf` 和 `cache.conf` 也运行 `diff`，数一数一共改了几处，和第 2 步的结果对比。
2. 再运行一次 `grep -rn "192.168.1.10" conf_test --include="*.conf"`，应该什么也找不到。（`--include` 只搜索指定的文件，排除 `.bak` 备份。）
3. 假设改错了，用备份恢复 `db.conf`：`cp conf_test/db.conf.bak conf_test/db.conf`。

第三档 · 挑战（选做）：如果把命令写成 `sed -i "s/192.168.1.1/10.0.0.2/g"`（点号没加反斜杠，也少写了一位），会发生什么？先**预览**（不加 `-i`）看看 `192.168.1.10` 和 `192.168.1.11` 分别变成了什么，解释原因。（编者的结果：`192.168.1.10` 变成了 `10.0.0.20`，看起来没问题，但不该动的 `192.168.1.11` 也变成了 `10.0.0.21`。）

**实验记录表**

| 项目 | 你的命令 | 结果 |
|---|---|---|
| 含旧地址的文件数和行数 | | |
| 预览时 `backup_host` 是否被改 | — | |
| 批量修改的命令 | | |
| 三个文件 `diff` 显示的修改处数 | | |
| 挑战：错误写法的结果 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| ``sed: -e expression #1, char 5: unterminated `s' command`` | `s/旧/新/` 少了最后一个 `/` | 检查斜杠是否是 3 个 |
| 地址里的 `/` 让 sed 报错 | 替换内容里有 `/`，和分隔符冲突 | 换一个分隔符，如 `s#http://old#http://new#g` |
| `.bak` 文件也被 `grep -r` 搜出来 | 备份里当然还有旧地址 | 加 `--include="*.conf"`，或检查完后删除 `.bak` |

**思考与练习**

1. 为什么第 3 步要先预览？如果直接 `sed -i` 而且没有备份，改错了怎么办？
2. 本实验只改了 3 个文件。如果服务器上有 50 个配置文件分布在不同目录里，你会怎样组合 `grep -rl` 和 `sed -i`？（提示：第 10 章的 `for` 循环，或 `xargs`。）

**实验报告要求**：提交记录表，附三个 `diff` 的输出截图。

## 本章小结

- 终端编辑器：**nano** 简单直观（++ctrl+o++ 保存、++ctrl+x++ 退出）；**vim** 有普通、插入、命令行三种模式，`i`/`a`/`o` 进入插入，++esc++ 回普通，`:` 进命令行；`:w` 保存、`:q` 退出、`:wq` 保存退出、`:q!` 强制退出；`dd`、`yy`、`p`、`u`、`/` 是最常用的按键。
- 每个命令有三个通道：**标准输入**（0）、**标准输出**（1）、**标准错误**（2）。**重定向**：`>` 覆盖、`>>` 追加、`<` 输入、`2>` 错误、`> 文件 2>&1` 全部写入、`2>/dev/null` 丢弃报错。
- **管道** `|` 把前一个命令的输出作为后一个命令的输入；“小工具 + 管道”是 Linux 的核心思想。
- 文本处理：`grep`（`-c -n -i -v -r -l`）挑行，`cut -d -f` 取列，`sort`（`-n -r -u`）排序，`uniq -c` 合并相邻重复并计数，`tr` 替换字符，`wc` 计数。经典组合：`cut | sort | uniq -c | sort -rn | head`。
- **正则表达式**五个符号：`^` 行首、`$` 行尾、`.` 任意字符、`*` 前一字符重复、`[ ]` 其中之一；`\.` 表示真正的点号。
- **sed** `s/旧/新/g` 替换，默认只输出不改文件，`-i.bak` 备份并修改；`-n "5,7p"` 显示指定行。**awk** `'{print $1, $9}'` 取列，`$NF` 最后一列，`-F` 指定分隔符，`'$9 == 500'` 按条件筛选。

```mermaid
mindmap
  root((第 4 章<br/>文本处理))
    编辑器
      nano
      vim 三种模式
      i a o Esc :wq :q!
      dd yy p u /
    重定向
      stdin stdout stderr
      > >> <
      2> 2>&1
      /dev/null
    管道
      流水线
      小工具组合
    文本工具
      grep -c -n -i -v -r
      cut -d -f
      sort -n -r uniq -c
      tr wc
    正则表达式
      re1["^ $ . * [ ]"]
      .* 与 \.
    sed 和 awk
      s/旧/新/g
      -i.bak
      print $1 $NF
      -F 分隔符
```

**下一章预告**

日志分析完，小许发现一个问题：`/etc` 下的文件他改不了，`/root` 他进不去，而方组长又要给三位新组员开账号、建一个大家都能读写的共享目录。下一章学习**用户、组与权限**：读懂 `ls -l` 第一列的 `rwxr-xr-x`，用 `chmod` 算出 755 和 644，用 `sudo` 安全地执行管理命令。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref4-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref4-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第 6 章讲重定向和管道，第 12 章讲 vi，第 19～20 章讲正则表达式和 sed、awk 等文本处理工具，与本章对应。</span>
- <span id="ref4-2"></span>[2] ROBBINS A, BEEBE N H F. Classic Shell Scripting[M]. Sebastopol: O'Reilly Media, 2005.
    <span class="ref-note">讲解 Unix 文本处理工具“小工具组合”思想的经典著作，正则表达式、sed、awk 有专门章节。</span>

**官方文档**

- <span id="ref4-3"></span>[3] Free Software Foundation. GNU Grep Manual[EB/OL]. [2026-11-01]. <https://www.gnu.org/software/grep/manual/>.
    <span class="ref-note">grep 各选项和基本正则表达式语法的官方说明，对应 4.4.1 节和 4.5 节。</span>
- <span id="ref4-4"></span>[4] Free Software Foundation. GNU sed Manual[EB/OL]. [2026-11-01]. <https://www.gnu.org/software/sed/manual/>.
    <span class="ref-note">sed 的 `s` 命令、`-i` 选项和地址写法的官方说明，对应 4.6.1 节。</span>
- <span id="ref4-5"></span>[5] NGINX. Module ngx_http_log_module[EB/OL]. [2026-11-01]. <https://nginx.org/en/docs/http/ngx_http_log_module.html>.
    <span class="ref-note">Nginx 访问日志的默认格式 combined 的定义，本章 access.log 的格式与它一致，对应 4.4.1 节。</span>
- <span id="ref4-6"></span>[6] Free Software Foundation. The GNU Awk User's Guide[EB/OL]. [2026-11-01]. <https://www.gnu.org/software/gawk/manual/>.
    <span class="ref-note">awk 语言的完整手册，字段 `$1`、`$NF`、`-F` 分隔符等基本概念见第 4 章，对应 4.6.2 节。</span>
- <span id="ref4-7"></span>[7] MOOLENAAR B, et al. Vim Help Files[EB/OL]. [2026-11-01]. <https://vimhelp.org/>.
    <span class="ref-note">vim 的官方帮助文档在线版，模式和常用命令见 `usr_02.txt`，对应 4.1 节。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="C" markdown>

**1.** 在 vim 中，从插入模式回到普通模式应按（　　）。

- A. `:`
- B. `i`
- C. ++esc++
- D. ++enter++

</div>

??? tip "答案与解析"
    **答案：C**

    ++esc++ 从任何模式回到普通模式。`i` 是从普通模式进入插入模式，`:` 是从普通模式进入命令行模式。

    考查：vim 模式切换 · 认知层次：记忆 · [回看 4.1.2](#412)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**2.** 在 vim 中修改了文件，想放弃修改直接退出，应输入（　　）。

- A. `:wq`
- B. `:q`
- C. `:w`
- D. `:q!`

</div>

??? tip "答案与解析"
    **答案：D**

    `:q!` 不保存强制退出。`:q` 在文件改过时会报 E37 拒绝退出。

    考查：vim 保存与退出 · 认知层次：应用 · [回看 4.1.3](#413)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**3.** 要把命令 `date` 的输出追加到 `log.txt` 末尾，而不覆盖原有内容，应使用（　　）。

- A. `date > log.txt`
- B. `date >> log.txt`
- C. `date < log.txt`
- D. `date | log.txt`

</div>

??? tip "答案与解析"
    **答案：B**

    `>>` 追加，`>` 覆盖，`<` 是输入重定向；管道右边必须是命令而不是文件。

    考查：输出重定向 · 认知层次：应用 · [回看 4.2.2](#422)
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

    考查：三个数据通道 · 认知层次：记忆 · [回看 4.2.1](#421)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**5.** 运行 `find / -name nginx.conf 2>/dev/null` 的作用是（　　）。

- A. 把找到的结果保存到 `/dev/null`
- B. 删除所有名为 `nginx.conf` 的文件
- C. 查找 `nginx.conf`，并丢弃查找过程中的报错信息
- D. 只显示报错信息

</div>

??? tip "答案与解析"
    **答案：C**

    `2>/dev/null` 把标准错误（如 Permission denied）送进“黑洞”，屏幕上只剩找到的结果。

    考查：/dev/null · 认知层次：理解 · [回看 4.2.4](#424)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**6.** 要显示 `app.conf` 中**不是**以 `#` 开头的行，应使用（　　）。

- A. `grep "#" app.conf`
- B. `grep -v "^#" app.conf`
- C. `grep -c "^#" app.conf`
- D. `grep "#$" app.conf`

</div>

??? tip "答案与解析"
    **答案：B**

    `^#` 匹配以 `#` 开头的行，`-v` 反向显示不匹配的行。C 只统计注释行的行数；D 匹配以 `#` 结尾的行。

    考查：grep -v 与正则表达式 · 认知层次：应用 · [回看 4.5](#45)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**7.** 命令 `cut -d " " -f 1 access.log | sort | uniq -c | sort -rn | head -5` 中，第一个 `sort` 的作用是（　　）。

- A. 按次数从大到小排序
- B. 删除重复的 IP
- C. 只保留前 5 个 IP
- D. 让相同的 IP 排在一起，便于 `uniq -c` 计数

</div>

??? tip "答案与解析"
    **答案：D**

    `uniq` 只合并相邻的重复行，必须先排序。按次数排序的是后面的 `sort -rn`。

    考查：经典统计组合 · 认知层次：理解 · [回看 4.4.5](#445)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**8.** 命令 `echo "port = 8000" | sed "s/8000/8080/"` 的输出是（　　）。

- A. `port = 8080`
- B. `port = 8000`
- C. `8080`
- D. 没有输出

</div>

??? tip "答案与解析"
    **答案：A**

    `s/旧/新/` 把 8000 替换为 8080，并输出整行。

    考查：sed 替换 · 认知层次：应用 · [回看 4.6.1](#461)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**9.** 要输出文件中每行的最后一列，可以使用（　　）。

- A. `awk '{print $0}'`
- B. `awk '{print $1}'`
- C. `awk '{print $NF}'`
- D. `cut -f last`

</div>

??? tip "答案与解析"
    **答案：C**

    `$NF` 表示最后一列（NF 是列数），`$0` 是整行，`$1` 是第一列。`cut` 没有 `last` 这种写法。

    考查：awk 取列 · 认知层次：应用 · [回看 4.6.2](#462)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABC" markdown>

**10.** 在 vim 普通模式下，可以进入插入模式的按键有（　　）。

- A. `i`
- B. `a`
- C. `o`
- D. `x`

</div>

??? tip "答案与解析"
    **答案：ABC**

    `i` 在光标前、`a` 在光标后、`o` 在下一行开始输入。`x` 是删除一个字符。

    考查：vim 插入模式 · 认知层次：记忆 · [回看 4.1.3](#413)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BD" markdown>

**11.** 能把命令的正常输出和报错信息都写进 `all.txt` 的写法有（　　）。

- A. `命令 > all.txt`
- B. `命令 > all.txt 2>&1`
- C. `命令 2> all.txt`
- D. `命令 &> all.txt`

</div>

??? tip "答案与解析"
    **答案：BD**

    A 只写入标准输出，C 只写入标准错误。`> 文件 2>&1` 和 `&> 文件` 都是两者一起写入。

    考查：错误重定向 · 认知层次：应用 · [回看 4.2.3](#423)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**12.** 关于正则表达式，下列说法正确的有（　　）。

- A. `^abc` 匹配以 abc 开头的行
- B. `a*` 匹配以 a 开头的任意字符串，和通配符一样
- C. `^$` 匹配空行
- D. `[0-9]` 匹配一个数字字符

</div>

??? tip "答案与解析"
    **答案：ACD**

    正则表达式中 `*` 表示前一个字符重复 0 次或多次，`a*` 是“0 个或多个 a”，和通配符的 `*` 含义不同。

    考查：正则表达式 · 认知层次：理解 · [回看 4.5](#45)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="AB" markdown>

**13.** 关于 `sed -i.bak "s/old/new/g" a.conf`，下列说法正确的有（　　）。

- A. 会直接修改 `a.conf`
- B. 修改前会把原文件备份为 `a.conf.bak`
- C. 每行只替换第一个 old
- D. 只在屏幕上显示结果，不修改文件

</div>

??? tip "答案与解析"
    **答案：AB**

    `-i` 直接修改文件，`.bak` 指定备份后缀；末尾的 `g` 表示替换一行中的所有匹配。

    考查：sed -i · 认知层次：理解 · [回看 4.6.1](#461)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** `ls > wc` 的作用是把 `ls` 的结果交给 `wc` 命令统计行数。

</div>

??? tip "答案与解析"
    **答案：×**

    `>` 右边是文件名，这条命令会把 `ls` 的结果写进一个叫 `wc` 的文件。交给命令要用管道 `ls | wc -l`。

    考查：管道与重定向的区别 · 认知层次：理解 · [回看 4.3](#43)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** `uniq` 只能合并相邻的重复行。

</div>

??? tip "答案与解析"
    **答案：√**

    所以通常要先 `sort` 再 `uniq`。

    考查：uniq · 认知层次：记忆 · [回看 4.4.3](#443)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** 不加 `-n` 时，`sort` 会把 2、3、10 排成 2、3、10 的顺序。

</div>

??? tip "答案与解析"
    **答案：×**

    不加 `-n` 按字符排序，结果是 10、2、3。按数字排序要用 `sort -n`。

    考查：sort -n · 认知层次：理解 · [回看 4.4.3](#443)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** 不加 `-i` 选项时，`sed` 只把处理结果输出到屏幕，不会修改原文件。

</div>

??? tip "答案与解析"
    **答案：√**

    这让我们可以先预览替换效果，确认后再加 `-i`。

    考查：sed 的工作方式 · 认知层次：记忆 · [回看 4.6.1](#461)
    { .quiz-meta }

**四、简答题**

**18.** 小许在 vim 里改完配置文件，输入 `:q` 后屏幕最下面显示 `E37: No write since last change (add ! to override)`。请解释这句话的意思，并说出两种处理办法和各自的结果。

??? tip "答案与解析"
    **参考答案：** 意思是“上次修改后还没有保存，如果确实要退出请加 !”。办法一：输入 `:wq`，保存修改并退出；办法二：输入 `:q!`，放弃这次修改，文件保持原样，退出 vim。如果输入的 `:` 变成了文字，说明还在插入模式，要先按 ++esc++。

    考查：vim 退出 · 认知层次：应用 · [回看 4.1.3](#413)
    { .quiz-meta }

**19.** 写出命令：从 `access.log` 中统计各状态码（第 9 列）出现的次数，按次数从多到少排列。并说明管道中每个命令的作用。

??? tip "答案与解析"
    **参考答案：** `cut -d " " -f 9 access.log | sort | uniq -c | sort -rn`（或 `awk '{print $9}' access.log | sort | uniq -c | sort -rn`）。`cut` 以空格为分隔符取出第 9 列状态码；`sort` 排序使相同状态码相邻；`uniq -c` 合并重复行并计数；`sort -rn` 按数字从大到小排序。本书数据的结果是 200 有 4515 次、404 有 251 次、304 有 181 次、500 有 53 次。

    考查：管道组合 · 认知层次：应用 · [回看 4.4.5](#445)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中用 `labs/ch04` 的数据完成并写出命令：① 统计 `train.log` 中含 `WARNING` 的行数；② 把 `app.conf` 中去掉注释和空行后的内容保存为 `app_clean.conf`；③ 用 `sed` 预览把 `app.conf` 中的 `INFO` 换成 `DEBUG` 的结果（不修改原文件）；④ 用 `awk` 取出 `train.log` 中每轮结束（含 `done`）的行的第 10 列。

??? tip "答案与解析"
    **参考做法：** ① `grep -c WARNING train.log`，结果为 1；② `grep -v "^#" app.conf | grep -v "^$" > app_clean.conf`；③ `sed "s/INFO/DEBUG/" app.conf`；④ `grep done train.log | awk '{print $10}'`，得到 10 个准确率，最后三个是 0.9000、0.9260、0.9220。

    考查：文本处理综合 · 认知层次：应用 · [回看 4.4](#44)
    { .quiz-meta }
