---
title: 第 2 章 命令行入门
description: 认识 Shell 和命令的格式，学会看懂报错、自己查帮助，掌握目录树、绝对路径和相对路径，用 pwd、cd、ls 在目录之间自由走动，并用 Tab、历史、别名和 PATH 提高效率
---

# 第 2 章 命令行入门

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 本章 3 个实验安排在课后完成（★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **说出**命令行的优点，**解释**终端、Shell 和 bash 的关系（理解）；
2. **拆分**一条命令中的命令名、选项和参数，**读懂**常见的三类报错（应用）；
3. 遇到不会的命令，**会用** `--help`、`man`、`tldr`、`help` 自己查用法（应用）；
4. **说出** Linux 目录树中常用目录的作用，**区分**绝对路径和相对路径，**用** `pwd`、`cd`、`ls` 在目录间移动和查看（应用）；
5. **会用** Tab 补全、命令历史和别名提高效率，**解释** PATH 环境变量的作用（应用）。

!!! info "先修要求"
    完成第 1 章的实验 1-1，能打开 Ubuntu 终端并看到提示符。还没装好的同学，本章所有练习都可以先在[网页模拟终端](../../sims/terminal/index.md)里做。

??? abstract "本章概念清单（17 个，点击查看定义和例子）"
    1. [命令行](../../appendix/glossary.md#g-命令行)
    2. [bash](../../appendix/glossary.md#g-bash)
    3. [选项](../../appendix/glossary.md#g-选项)
    4. [参数](../../appendix/glossary.md#g-参数)
    5. [内置命令](../../appendix/glossary.md#g-内置命令)
    6. [man 手册](../../appendix/glossary.md#g-man-手册)
    7. [根目录](../../appendix/glossary.md#g-根目录)
    8. [家目录](../../appendix/glossary.md#g-家目录)
    9. [工作目录](../../appendix/glossary.md#g-工作目录)
    10. [绝对路径](../../appendix/glossary.md#g-绝对路径)
    11. [相对路径](../../appendix/glossary.md#g-相对路径)
    12. [隐藏文件](../../appendix/glossary.md#g-隐藏文件)
    13. [Tab 补全](../../appendix/glossary.md#g-Tab-补全)
    14. [命令历史](../../appendix/glossary.md#g-命令历史)
    15. [别名](../../appendix/glossary.md#g-别名)
    16. [环境变量](../../appendix/glossary.md#g-环境变量)
    17. [PATH](../../appendix/glossary.md#g-PATH)

## 情景导入

第二天一早，老马在聊天群里给小许发来第一个任务：“服务器上的日志都在 /var/log 下面，你去看看有哪些文件，把文件名发给我。”

小许打开终端，盯着提示符 `xiaoxu@xinghuo:~$` 发了半天呆：/var/log 是什么？怎么“去”那里？到了以后怎么“看”？他试着输入 `open /var/log`，屏幕上冒出一行英文报错；又试了 `dir`，倒是出来一些字，可是和他想要的不一样。

老马走过来，看了一眼屏幕：“命令行就像跟一个只认死理的同事说话：话要按格式说，说错了它会告诉你哪里错。你先学会三件事：命令怎么写、报错怎么看、不会了怎么查。然后再认识 Linux 的目录树，用 `cd` 和 `ls` 走来走去，就像在 Windows 里双击文件夹一样。”

本章就从这三件事开始。学完以后，你不但能完成老马的任务，还能自己查到任何一条陌生命令的用法。

## 2.1 为什么要用命令行 { #21 }

### 2.1.1 图形界面和命令行 { #211 }

在 Windows 里，打开文件夹、复制文件、改设置，都是用鼠标点。这种方式叫**图形用户界面**（GUI）。Linux 也有图形界面，但在服务器上，几乎所有工作都用[**命令行**](../../appendix/glossary.md#g-命令行 "通过输入文字命令来操作计算机的界面方式，与用鼠标点击的图形界面相对"){ .term }（CLI）完成：在终端里输入一行文字命令，按回车，系统执行后把结果显示出来。

为什么服务器偏爱命令行？

| 比较 | 图形界面 | 命令行 |
|---|---|---|
| 学习难度 | 容易上手，看图就会 | 要记命令，开始有点难 |
| 占用资源 | 要显卡、要内存跑桌面 | 几乎不占资源，服务器可以把资源全留给业务 |
| 远程操作 | 要传输画面，网络慢时很卡 | 只传输文字，网络差也流畅 |
| 批量处理 | 改 1000 个文件要点 1000 次 | 一条命令或一个脚本就能完成 |
| 可记录、可重复 | 操作过程很难记录 | 命令可以复制、保存、发给同事照着做 |

最后一条特别重要：在团队里，老马把一串命令发给小许，小许照着粘贴运行，结果就和老马的一模一样。这是图形界面做不到的。

### 2.1.2 终端、Shell 和 bash { #212 }

第 1 章说过，**Shell** 是用户和内核之间的命令解释器。打开终端时，里面就自动运行着一个 Shell，负责显示提示符、读入你输入的命令、找到程序并运行它。三者的关系可以这样记：

- **终端**是“窗口”，负责显示文字、接收键盘输入；
- **Shell** 是窗口里的“接待员”，负责理解命令；
- [**bash**](../../appendix/glossary.md#g-bash "GNU 项目开发的 Shell，Ubuntu 和 openEuler 默认使用的命令解释器"){ .term } 是这位接待员的名字。Shell 有很多种，Ubuntu 和 openEuler 默认的都是 **bash**（Bourne Again SHell）<sup class="cite">[[2]](#ref2-2)</sup>。

想知道自己用的是哪个 Shell，看环境变量 `SHELL`（2.8 节讲环境变量）；系统里装了哪些 Shell，看 `/etc/shells` 文件：

```text
xiaoxu@xinghuo:~$ echo $SHELL
/bin/bash
xiaoxu@xinghuo:~$ cat /etc/shells
# /etc/shells: valid login shells
/bin/sh
/usr/bin/sh
/bin/bash
/usr/bin/bash
/bin/rbash
/usr/bin/rbash
/usr/bin/dash
```

`echo` 的意思是“把后面的内容显示出来”，`$SHELL` 表示取出变量 SHELL 的值。可以看到，当前用户用的是 `/bin/bash`。本书的所有命令都在 bash 里运行。

## 2.2 命令的格式 { #22 }

### 2.2.1 三部分：命令、选项、参数 { #221 }

第 1 章敲过的 `uname -r`、`cat /etc/os-release`，其实都遵循同一个格式<sup class="cite">[[6]](#ref2-6)</sup>：

```text
命令名  [选项]  [参数]
  ls     -l     /var/log
```

- **命令名**：要做什么，比如 `ls`（列出目录内容）。必须写在最前面。
- [**选项**](../../appendix/glossary.md#g-选项 "写在命令名后面、用来调整命令行为的部分，一般以 - 或 -- 开头"){ .term }：怎么做，用来调整命令的行为，一般以减号开头，比如 `-l` 表示“用长格式显示”。
- [**参数**](../../appendix/glossary.md#g-参数 "命令要处理的对象，如文件名或目录名"){ .term }：对谁做，也就是命令要处理的对象，比如目录 `/var/log`。

方括号 `[ ]` 表示“可以省略”。`ls` 不加任何选项和参数也能运行，这时它列出当前目录的内容。三部分之间**用空格隔开**，空格多几个没关系，但不能没有。

!!! warning "考点"
    命令的一般格式是“命令名 [选项] [参数]”。要能从一条命令中指出哪部分是选项、哪部分是参数。例如 `ls -a /etc` 中，`-a` 是选项，`/etc` 是参数。

### 2.2.2 短选项和长选项 { #222 }

选项有两种写法：

| 写法 | 格式 | 例子 | 说明 |
|---|---|---|---|
| 短选项 | 一个减号 + 一个字母 | `ls -a` | 好敲，适合在终端里用 |
| 长选项 | 两个减号 + 一个单词 | `ls --all` | 好懂，适合写在脚本里 |
| 合并短选项 | 一个减号 + 多个字母 | `ls -la` | 等于 `ls -l -a` |
| 带值的选项 | 选项后面跟一个值 | `ls --sort=size`、`head -n 5` | 值可以用 `=` 连接，也可以用空格隔开 |

`ls -a` 和 `ls --all` 效果完全一样，`-a` 就是 `--all` 的简写。多个短选项可以合并，`ls -l -a -h` 可以写成 `ls -lah`，字母的顺序一般不影响结果。

### 2.2.3 区分大小写，空格不能乱 { #223 }

Linux 的命令、选项和文件名都**区分大小写**。`ls -r`（倒序）和 `ls -R`（显示子目录）是两个完全不同的选项；`LS` 也不是 `ls`。初学者最常犯的三个格式错误：

| 错误写法 | 问题 | 正确写法 |
|---|---|---|
| `ls-l` | 命令和选项之间没有空格，bash 以为你要运行一个叫 `ls-l` 的命令 | `ls -l` |
| `ls - l` | 减号和字母之间多了空格 | `ls -l` |
| `LS -l` | 命令名大小写写错 | `ls -l` |

## 2.3 看懂报错 { #23 }

命令出错时，系统一定会告诉你原因，只是用的是英文。不要害怕报错，**读懂报错是排错的第一步**。绝大多数报错都是下面三类之一。

### 2.3.1 命令找不到 { #231 }

```text
xiaoxu@xinghuo:~$ ls-l
ls-l: command not found
xiaoxu@xinghuo:~$ pyhton3
Command 'pyhton3' not found, did you mean:
  command 'python3' from deb python3 (3.12.3-0ubuntu2.1)
Try: sudo apt install <deb name>
```

`command not found` 的意思是“找不到这个命令”。原因通常有两个：**命令名拼错了**（如 `ls-l`、`pyhton3`），或者**这个软件没有安装**。Ubuntu 很贴心，能猜出你想输入什么（did you mean），还会告诉你缺的软件在哪个包里。注意 `Try: sudo apt install <deb name>` 是通用提示，拼错的时候照着装是没用的，应该先检查拼写。

### 2.3.2 文件或目录不存在 { #232 }

```text
xiaoxu@xinghuo:~$ ls /nothere
ls: cannot access '/nothere': No such file or directory
xiaoxu@xinghuo:~$ cd /nothere
bash: cd: /nothere: No such file or directory
```

`No such file or directory`：命令本身没问题，但你给的**参数**（文件或目录）不存在。检查路径有没有拼错、大小写对不对、是不是少了一个 `/`。报错的格式一般是“命令名: 出问题的对象: 原因”，冒号把它们隔开，从左往右读就知道是哪条命令、对哪个文件、出了什么问题。

### 2.3.3 选项不对 { #233 }

```text
xiaoxu@xinghuo:~$ ls -z
ls: invalid option -- 'z'
Try 'ls --help' for more information.
xiaoxu@xinghuo:~$ ls --helpp
ls: unrecognized option '--helpp'
Try 'ls --help' for more information.
```

`invalid option`（无效的选项）和 `unrecognized option`（不认识的选项）说明**选项**写错了。第二行提示你运行 `ls --help` 查看正确的选项，这就是下一节要学的。

!!! tip "报错三问"
    看到报错，先问自己三个问题：① 是哪条命令报的错（冒号前面的名字）？② 是命令名、选项还是参数出了问题？③ 关键词是什么（not found、No such file、invalid option、Permission denied）？把关键词记下来，大部分问题都能自己解决。`Permission denied`（权限不够）留到第 5 章讲。

## 2.4 不会就查：四种帮助 { #24 }

Linux 的命令成百上千，谁也记不全。老马说：“会查比会背重要。”Linux 自带了完整的帮助系统。

### 2.4.1 `--help`：最快的速查 { #241 }

绝大多数命令都支持 `--help` 选项，显示简短的用法说明：

```text
xiaoxu@xinghuo:~$ ls --help
Usage: ls [OPTION]... [FILE]...
List information about the FILEs (the current directory by default).
Sort entries alphabetically if none of -cftuvSUX nor --sort is specified.

Mandatory arguments to long options are mandatory for short options too.
  -a, --all                  do not ignore entries starting with .
  -A, --almost-all           do not list implied . and ..
      --author               with -l, print the author of each file
  -b, --escape               print C-style escapes for nongraphic characters
（后面还有很多行，省略）
```

第一行 `Usage: ls [OPTION]... [FILE]...` 就是 `ls` 的命令格式：选项（OPTION）和文件（FILE）都可以省略（方括号），都可以写多个（省略号）。下面每一行是一个选项，左边是短选项和长选项，右边是说明。比如 `-a, --all` 的说明是“不要忽略以 . 开头的条目”，也就是显示隐藏文件。

输出太长，一屏看不完？可以在后面加 `| less` 分页查看：`ls --help | less`，按空格翻页，按 `q` 退出。`|` 叫管道，第 4 章会详细讲。

### 2.4.2 `man`：完整的说明书 { #242 }

`man` 是 manual（手册）的缩写，几乎每条命令都有一份[**man 手册**](../../appendix/glossary.md#g-man-手册 "Linux 自带的命令和配置文件说明书，按章节编排，用 man 命令查看"){ .term }<sup class="cite">[[5]](#ref2-5)</sup>。运行 `man ls`，屏幕上会显示 `ls` 的完整说明：

```text
LS(1)                            User Commands                           LS(1)

NAME
       ls - list directory contents

SYNOPSIS
       ls [OPTION]... [FILE]...

DESCRIPTION
       List  information  about  the FILEs (the current directory by default).
       Sort entries alphabetically if none of -cftuvSUX nor --sort  is  speci‐
       fied.
（后面省略）
```

man 手册的结构是固定的：NAME（名称和一句话说明）、SYNOPSIS（命令格式）、DESCRIPTION（详细说明和每个选项）、后面通常还有 EXAMPLES（例子）、SEE ALSO（相关命令）等。看 man 手册时用这些按键：

| 按键 | 作用 |
|---|---|
| 空格 / ++page-down++ | 向下翻一页 |
| `b` / ++page-up++ | 向上翻一页 |
| ++up++ ++down++ | 上下移动一行 |
| `/关键词` 回车 | 向下搜索关键词，按 `n` 跳到下一个 |
| `q` | 退出 |

第一行的 `LS(1)` 里，括号中的数字是**章节号**。man 手册分成好几个章节，最常用的是：1 普通用户命令，5 配置文件的格式，8 系统管理命令。同一个名字可能出现在不同章节，比如 `passwd` 既是一条命令（改密码），又是一个文件（`/etc/passwd`）。`man -f` 可以列出某个名字在哪些章节有手册（和 `whatis` 命令作用相同）：

```text
xiaoxu@xinghuo:~$ man -f passwd
passwd (1)           - change user password
passwd (1ssl)        - OpenSSL application commands
passwd (5)           - the password file
```

`man passwd` 默认打开第 1 章的命令说明；要看 `/etc/passwd` 文件的格式，运行 `man 5 passwd`。

!!! warning "考点"
    `man` 的常用按键（空格翻页、`/` 搜索、`q` 退出）和章节号的含义（1 用户命令、5 文件格式、8 管理命令）是 HCIA 和期末考试的常考点。

!!! note "openEuler 怎么做"
    openEuler 里 `--help`、`man` 的用法完全相同。如果是最小安装，可能提示 `bash: man: command not found`，用 `sudo dnf install man-db man-pages` 安装即可（第 6 章讲 dnf）。

### 2.4.3 `tldr`：中文例子速查 { #243 }

man 手册内容全，但是英文、篇幅长。`tldr`（Too Long; Didn't Read，“太长不看”）是一个开源社区项目，为常用命令整理了**最常用的几个例子**，而且有中文版<sup class="cite">[[4]](#ref2-4)</sup>。Ubuntu 上第一次使用要先安装并下载例子库：

```bash
sudo apt install tldr      # 安装（第 6 章会详细讲 apt）
tldr --update              # 下载例子库，需要联网
tldr -L zh ls              # 查看 ls 的中文例子
```

运行结果（节选）：

```text
ls

列出目录中的内容。
更多信息：https://www.gnu.org/software/coreutils/manual/html_node/ls-invocation.html。

 - 列出包含隐藏文件的所有文件：
   ls [-a|--all]

 - 列出包含隐藏文件的所有文件信息，包括权限，所有者，大小和修改日期：
   ls [-la|-l --all]

 - 列出所有文件信息，大小用人类可读的单位表示（KiB, MiB, GiB）：
   ls [-lh|-l --human-readable]
```

`[-a|--all]` 表示“`-a` 或 `--all` 任选一个”。`tldr` 适合“我大概知道这个命令，想看看怎么用”的时候；要弄清每个选项的确切含义，还是要看 man 手册。如果 `tldr --update` 下载失败，可以用网页版（在浏览器里搜索“tldr ls”），或者在网页模拟终端里体验。

### 2.4.4 `help` 和 `type`：内置命令怎么查 { #244 }

试试 `man cd`，你会发现 Ubuntu 上没有 cd 的单独手册。这是因为 `cd` 不是一个独立的程序，而是 bash 自带的[**内置命令**](../../appendix/glossary.md#g-内置命令 "bash 自带的命令，不是独立的程序文件，用 help 查看帮助"){ .term }。用 `type` 可以查出一个命令属于哪一类：

```text
xiaoxu@xinghuo:~$ type cd
cd is a shell builtin
xiaoxu@xinghuo:~$ type ls
ls is aliased to `ls --color=auto'
xiaoxu@xinghuo:~$ type pwd
pwd is a shell builtin
```

`shell builtin` 表示内置命令；`aliased` 表示这是一个别名（2.7 节讲）。内置命令用 `help` 查：

```text
xiaoxu@xinghuo:~$ help cd
cd: cd [-L|[-P [-e]] [-@]] [dir]
    Change the shell working directory.

    Change the current directory to DIR.  The default DIR is the value of the
    HOME shell variable.
（后面省略）
```

四种帮助怎么选？记住这张表：

| 方法 | 适合什么时候 | 例子 |
|---|---|---|
| `命令 --help` | 忘了某个选项，快速查一下 | `ls --help` |
| `man 命令` | 想完整了解一个命令或配置文件 | `man ls`、`man 5 passwd` |
| `tldr 命令` | 想看最常用的中文例子 | `tldr -L zh tar` |
| `help 命令` | 查 bash 内置命令（`type` 显示 builtin 的） | `help cd` |

## 2.5 Linux 的目录树 { #25 }

### 2.5.1 一切从根目录开始 { #251 }

Windows 有 C 盘、D 盘，每个盘各有一套文件夹。Linux 没有“盘符”，所有文件和目录都放在**一棵倒过来的树**上，树根叫[**根目录**](../../appendix/glossary.md#g-根目录 "Linux 目录树的最顶层，写作 /，所有文件和目录都在它下面"){ .term }，写作一个斜杠 `/`。硬盘、U 盘、光盘都“挂”在这棵树的某个树枝上（第 8 章讲挂载）。Linux 里的“目录”就是 Windows 里的“文件夹”。

```text
/                      根目录，一切的起点
├── bin  -> usr/bin    基本命令（ls、cat 等），现在指向 /usr/bin
├── etc                系统和软件的配置文件
├── home               普通用户的家目录
│   ├── xiaoxu         小许的家目录
│   └── laoma          老马的家目录
├── opt                额外安装的第三方软件
├── root               root 用户的家目录
├── tmp                临时文件，重启后可能被清空
├── usr                系统软件和程序（usr/bin、usr/share……）
└── var                经常变化的数据
    ├── log            日志文件
    └── www            网站文件
```

在你的 Ubuntu 里运行 `ls /`，可以看到根目录下的全部目录：

```text
xiaoxu@xinghuo:~$ ls /
bin                etc                lib64  proc  sbin.usr-is-merged  usr
bin.usr-is-merged  home               media  root  srv                 var
boot               lib                mnt    run   sys
dev                lib.usr-is-merged  opt    sbin  tmp
```

（不同安装方式看到的目录略有差别，比如虚拟机里还有 `lost+found`、`snap`，WSL 里可能还有 `init`。）这些目录的名字和用途大多遵循**文件系统层次标准**（FHS）<sup class="cite">[[3]](#ref2-3)</sup>，所以不管哪个发行版，配置文件都在 `/etc`，日志都在 `/var/log`。现阶段先记住下表中最常用的几个，第 3 章还会详细讲。

| 目录 | 放什么 | 记忆方法 |
|---|---|---|
| `/etc` | 配置文件 | “et cetera”，系统的各种设置 |
| `/home` | 普通用户的家目录 | 每个人的“家” |
| `/root` | root 的家目录 | 管理员单独住 |
| `/var/log` | 日志 | variable（变化的）+ log |
| `/tmp` | 临时文件 | temporary |
| `/usr/bin` | 大多数命令程序 | binary（二进制程序） |
| `/opt` | 第三方软件 | optional（可选的） |

### 2.5.2 家目录和 `~` { #252 }

每个用户在 `/home` 下都有一个自己的目录，叫[**家目录**](../../appendix/glossary.md#g-家目录 "每个用户专属的目录，普通用户一般是 /home/用户名，简写为 ~"){ .term }（home directory），小许的是 `/home/xiaoxu`。普通用户在自己的家目录里可以随意新建、修改、删除文件；家目录外面的大部分地方只能看，不能改。

家目录有一个简写：**`~`**（键盘左上角的波浪号）。提示符 `xiaoxu@xinghuo:~$` 中的 `~`，就表示小许当前在自己的家目录。`~laoma` 表示老马的家目录 `/home/laoma`。

### 2.5.3 绝对路径和相对路径 { #253 }

**路径**就是文件在目录树上的“地址”。写地址有两种方式：

- [**绝对路径**](../../appendix/glossary.md#g-绝对路径 "从根目录 / 开始写的完整路径，在任何位置使用都指向同一个文件"){ .term }：从根目录 `/` 开始写的完整地址，比如 `/var/log/nginx`。不管你现在在哪里，绝对路径指的都是同一个地方，就像“××省××市××路 8 号”。
- [**相对路径**](../../appendix/glossary.md#g-相对路径 "从当前目录出发写的路径，不以 / 开头，可以用 . 和 .."){ .term }：从**当前所在的目录**出发写的地址，**不以 `/` 开头**，比如当前在 `/var` 时，`log/nginx` 就指 `/var/log/nginx`。它就像“出门左转第二家”，换个地方出发，意思就变了。

相对路径里常用两个特殊符号：

| 符号 | 含义 | 例子（假设当前在 `/var/log`） |
|---|---|---|
| `.` | 当前目录 | `./nginx` 就是 `/var/log/nginx` |
| `..` | 上一级目录（父目录） | `..` 是 `/var`，`../www` 是 `/var/www`，`../..` 是 `/` |

!!! warning "考点"
    判断绝对路径还是相对路径，只看第一个字符：以 `/` 开头的是绝对路径（以 `~` 开头的会被 bash 换成绝对路径），其余的都是相对路径。`.` 是当前目录，`..` 是上一级目录，`~` 是家目录。

下面的动画是一棵简化的目录树。点击任意目录，看从当前位置出发的绝对路径和相对路径；在终端里输入 `cd` 走过去，看蓝色的“当前位置”怎样移动；最后用“闯关”检验一下自己。

<iframe class="sim-frame" src="../../sims/path-nav/main.html" height="720" loading="lazy" title="路径导航"></iframe>

动画：路径导航。蓝底是当前所在目录，点击目录显示绝对路径和相对路径；“闯关”随机出题，系统会把你写的路径真正走一遍来判断对错。
{ .sim-caption }

## 2.6 三个最常用的命令：pwd、cd、ls { #26 }

### 2.6.1 `pwd`：我在哪里 { #261 }

在命令行里，任何时候你都“站”在某个目录里，这个目录叫[**工作目录**](../../appendix/glossary.md#g-工作目录 "用户当前所在的目录，也叫当前目录，用 pwd 查看"){ .term }（也叫当前目录）。`pwd`（print working directory）显示工作目录的绝对路径：

```text
xiaoxu@xinghuo:~$ pwd
/home/xiaoxu
```

提示符里也能看出当前目录（`~`），但提示符有时会省略，`pwd` 给出的是准确的完整路径。

### 2.6.2 `cd`：去哪里 { #262 }

`cd`（change directory）切换工作目录，参数是要去的目录，绝对路径和相对路径都可以。小许按老马的要求去 `/var/log`，再练习几种常用写法：

```text
xiaoxu@xinghuo:~$ cd /var/log
xiaoxu@xinghuo:/var/log$ pwd
/var/log
xiaoxu@xinghuo:/var/log$ cd ..
xiaoxu@xinghuo:/var$ cd log
xiaoxu@xinghuo:/var/log$ cd
xiaoxu@xinghuo:~$ cd -
/var/log
xiaoxu@xinghuo:/var/log$ cd ~
xiaoxu@xinghuo:~$ cd /
xiaoxu@xinghuo:/$ cd /usr/share/doc
xiaoxu@xinghuo:/usr/share/doc$ cd ../..
xiaoxu@xinghuo:/usr$
```

注意每次 `cd` 之后，提示符里冒号后面的目录跟着变了。把 `cd` 的几种特殊写法整理成表：

| 命令 | 去哪里 |
|---|---|
| `cd /var/log` | 绝对路径指定的目录 |
| `cd log` | 当前目录下的 `log` 目录（相对路径） |
| `cd ..` | 上一级目录 |
| `cd ../..` | 上两级目录 |
| `cd` 或 `cd ~` | 自己的家目录 |
| `cd -` | 上一次所在的目录（会先显示这个目录），在两个目录之间来回切换很方便 |

`cd` 成功时**什么也不显示**，这是 Linux 的习惯：“没有消息就是好消息”。只有出错时才会显示报错。

### 2.6.3 `ls`：这里有什么 { #263 }

`ls`（list）列出目录里的内容。不加参数时列出当前目录，加参数时列出指定的目录。老马的任务就是 `ls /var/log`：

```text
xiaoxu@xinghuo:~$ cd /var/log
xiaoxu@xinghuo:/var/log$ ls
README            apt            btmp      faillog  lastlog  private  wtmp
alternatives.log  bootstrap.log  dpkg.log  journal  nginx    sysstat
```

在终端里，Ubuntu 会用不同颜色区分文件类型：蓝色是目录，青色是链接，白色是普通文件。打印出来的书上看不到颜色，加 `-F` 选项可以在名字后面加一个类型符号：`/` 是目录，`@` 是链接，`*` 是可执行程序：

```text
xiaoxu@xinghuo:/var/log$ ls -F
README@           apt/           btmp      faillog   lastlog  private/  wtmp
alternatives.log  bootstrap.log  dpkg.log  journal/  nginx/   sysstat/
```

`ls` 最常用的选项如下。它们可以合并使用，比如 `ls -lah`。

| 选项 | 作用 |
|---|---|
| `-l` | 长格式（long），每行显示一个文件的详细信息 |
| `-a` | 显示全部（all），包括以 `.` 开头的隐藏文件 |
| `-h` | 和 `-l` 一起用，大小显示为 K、M、G（human-readable） |
| `-d` | 显示目录本身的信息，而不是目录里面的内容 |
| `-F` | 名字后面加类型符号 |
| `-t` | 按修改时间排序，最新的在前 |
| `-r` | 倒序（reverse） |
| `-R` | 递归（Recursive），连子目录里的内容一起列出 |

### 2.6.4 读懂 `ls -l` 和隐藏文件 { #264 }

在家目录运行 `ls -a` 和 `ls -l`：

```text
xiaoxu@xinghuo:~$ ls -a
.  ..  .bash_logout  .bashrc  .profile  xunbao
xiaoxu@xinghuo:~$ ls -l
total 4
drwxrwxr-x 4 xiaoxu xiaoxu 4096 Nov  1 10:08 xunbao
```

`ls -a` 多出来的 `.bashrc`、`.profile` 等，名字以点开头，叫[**隐藏文件**](../../appendix/glossary.md#g-隐藏文件 "名字以点开头的文件或目录，ls 默认不显示，要用 ls -a 查看"){ .term }。它们大多是配置文件，平时不需要看到，所以 `ls` 默认不显示。`.` 和 `..` 就是上一节的“当前目录”和“上一级目录”。

`ls -l` 的每一行有 7 列信息，以 `ls -lh` 查看两个系统文件为例：

```text
xiaoxu@xinghuo:~$ ls -lh /etc/passwd /usr/bin/python3.12
-rw-r--r-- 1 root root 1.2K Nov  1 09:53 /etc/passwd
-rwxr-xr-x 1 root root 7.7M Aug 31 18:18 /usr/bin/python3.12
```

| 列 | 例子 | 含义 |
|---|---|---|
| 1 | `-rw-r--r--` | 第 1 个字符是类型（`-` 普通文件，`d` 目录，`l` 链接），后 9 个字符是权限（第 5 章讲） |
| 2 | `1` | 链接数（第 3 章讲） |
| 3 | `root` | 所有者（属于哪个用户） |
| 4 | `root` | 所属组 |
| 5 | `1.2K` | 大小（加 `-h` 才显示成 K、M） |
| 6 | `Nov  1 09:53` | 最后修改时间 |
| 7 | `/etc/passwd` | 文件名 |

第一行 `total 4` 是这些文件一共占用的磁盘块数，可以先不管。

想看 `/etc` 这个目录本身的信息而不是它里面的几百个文件，用 `-d`：

```text
xiaoxu@xinghuo:~$ ls -ld /etc
drwxr-xr-x 1 root root 4096 Nov  1 10:08 /etc
```

第一个字符是 `d`，说明 `/etc` 是一个目录。

## 2.7 让命令行更顺手 { #27 }

### 2.7.1 Tab 补全：少打字、不打错 { #271 }

[**Tab 补全**](../../appendix/glossary.md#g-Tab-补全 "输入命令或路径的前几个字母后按 Tab 键，由 Shell 自动补全剩余部分"){ .term }是命令行里最重要的技巧，没有之一。输入命令名或路径的前几个字母，按 ++tab++ 键，bash 会自动补全剩下的部分：

- 输入 `cd /va`，按 ++tab++，自动变成 `cd /var/`；再输入 `lo`，按 ++tab++，变成 `cd /var/log/`；
- 如果有多个可能（如 `/var/l` 后面有 `lib`、`local`、`lock`、`log`），按一次没反应，**连按两次** ++tab++ 会列出所有候选，再多输入一两个字母，按 ++tab++ 继续补全；
- 命令名也能补全：输入 `hostn`，按 ++tab++，变成 `hostname`。

Tab 补全不仅省时间，还能**防止打错**：如果按 ++tab++ 补不出来，多半是前面的字母已经打错了，或者那个文件根本不存在。养成“打几个字母就按 Tab”的习惯。

### 2.7.2 命令历史 { #272 }

bash 会记住你输入过的命令，这叫[**命令历史**](../../appendix/glossary.md#g-命令历史 "Shell 记录用户输入过的命令，可以翻出来重复执行"){ .term }：

| 操作 | 作用 |
|---|---|
| ++up++ / ++down++ | 翻出上一条 / 下一条命令，修改后回车即可再次运行 |
| `history` | 列出历史命令，每条前面有编号 |
| `!编号` | 运行指定编号的命令，如 `!25` |
| `!!` | 运行上一条命令 |
| ++ctrl+r++ | 输入关键词，搜索历史命令，再按 ++ctrl+r++ 找更早的一条，回车运行 |

历史命令保存在家目录的隐藏文件 `~/.bash_history` 里，退出终端后下次还在。

### 2.7.3 常用快捷键 { #273 }

| 快捷键 | 作用 |
|---|---|
| ++ctrl+c++ | 中止正在运行的命令，或放弃当前输入的这一行 |
| ++ctrl+l++ | 清屏，和 `clear` 命令一样 |
| ++ctrl+a++ / ++ctrl+e++ | 光标跳到行首 / 行尾 |
| ++ctrl+u++ | 删除光标前面的全部内容 |
| ++ctrl+d++ | 在空行上按，退出当前 Shell（等于 `exit`） |

!!! tip "终端里的复制和粘贴"
    在 Linux 终端里，++ctrl+c++ 是“中止”，不是复制！复制粘贴用 ++ctrl+shift+c++ 和 ++ctrl+shift+v++。在 Windows Terminal（WSL）里，选中文字后右键或按 ++ctrl+c++ 复制（选中状态下 Ctrl+C 是复制），右键或 ++ctrl+v++ 粘贴。

### 2.7.4 别名：给长命令起个短名字 { #274 }

[**别名**](../../appendix/glossary.md#g-别名 "给一条命令起的简短替代名字，用 alias 定义"){ .term }（alias）可以给一条常用的长命令起一个短名字。Ubuntu 已经预先定义了几个，用 `alias` 命令可以列出来（节选）：

```text
xiaoxu@xinghuo:~$ alias
alias grep='grep --color=auto'
alias l='ls -CF'
alias la='ls -A'
alias ll='ls -alF'
alias ls='ls --color=auto'
```

所以在 Ubuntu 里输入 `ll`，实际运行的是 `ls -alF`；输入 `ls`，实际运行的是 `ls --color=auto`，这就是 `ls` 有颜色的原因，也是 2.4.4 节 `type ls` 显示 `aliased` 的原因。

自己定义别名的格式是 `alias 名字='命令'`，等号两边**不能有空格**：

```bash
alias cdlog='cd /var/log'
cdlog          # 等于 cd /var/log
unalias cdlog  # 删除这个别名
```

直接在终端里定义的别名，关闭终端就没了。想让它永久生效，要把这一行写进家目录下的 `~/.bashrc` 文件。每次打开终端，bash 都会先运行这个文件里的命令。改完后运行 `source ~/.bashrc` 让它马上生效（实验 2-3 会一步步做）。

## 2.8 环境变量与 PATH { #28 }

### 2.8.1 什么是环境变量 { #281 }

bash 里保存着一些“设置项”，每一项有名字和值，叫[**环境变量**](../../appendix/glossary.md#g-环境变量 "Shell 和程序使用的带名字的设置项，用 $名字 取出它的值"){ .term }。变量名一般用大写字母，在名字前面加 `$` 就能取出它的值：

```text
xiaoxu@xinghuo:~$ echo $HOME
/home/xiaoxu
xiaoxu@xinghuo:~$ echo "我在 $PWD"
我在 /home/xiaoxu
```

| 变量 | 含义 |
|---|---|
| `HOME` | 当前用户的家目录，`cd` 不带参数时就去这里 |
| `USER` | 当前用户名 |
| `PWD` | 当前工作目录 |
| `SHELL` | 当前用户的 Shell |
| `PATH` | 查找命令的目录列表 |
| `LANG` | 语言设置，如 `C.UTF-8`、`zh_CN.UTF-8` |

### 2.8.2 PATH：bash 到哪里找命令 { #282 }

你输入 `ls`，bash 怎么知道要运行 `/usr/bin/ls`？答案就在 [**PATH**](../../appendix/glossary.md#g-PATH "保存命令查找目录的环境变量，各目录用冒号隔开，Shell 按顺序在其中查找命令"){ .term } 变量里：

```text
xiaoxu@xinghuo:~$ echo $PATH
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
xiaoxu@xinghuo:~$ which ls
/usr/bin/ls
```

PATH 是一串用冒号 `:` 隔开的目录。你输入一个命令名，bash 就按顺序到这些目录里找同名的程序，找到第一个就运行；全部找完还找不到，就报 `command not found`。`which` 命令能查出 bash 实际找到的是哪个文件。

星火小组把自己写的小工具放在 `/opt/xinghuo/bin` 目录里。小许试着运行其中的 `xh-hello`：

```text
xiaoxu@xinghuo:~$ xh-hello
xh-hello: command not found
xiaoxu@xinghuo:~$ /opt/xinghuo/bin/xh-hello
星火小组工具箱 v1.0
```

程序明明存在，为什么找不到？因为 `/opt/xinghuo/bin` 不在 PATH 里。用完整路径运行就没问题。如果想直接输入名字就能运行，就把这个目录加到 PATH 的末尾：

```text
xiaoxu@xinghuo:~$ export PATH=$PATH:/opt/xinghuo/bin
xiaoxu@xinghuo:~$ echo $PATH
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/opt/xinghuo/bin
xiaoxu@xinghuo:~$ xh-hello
星火小组工具箱 v1.0
xiaoxu@xinghuo:~$ which xh-hello
/opt/xinghuo/bin/xh-hello
```

`export PATH=$PATH:/opt/xinghuo/bin` 的意思是：新的 PATH = 原来的 PATH + 冒号 + 新目录。**千万不要漏掉 `$PATH:`**，否则 PATH 里只剩下新目录，`ls`、`cat` 这些命令全都会“找不到”。和别名一样，`export` 只对当前终端有效，想永久生效要写进 `~/.bashrc`。

!!! danger "PATH 改坏了怎么办"
    如果不小心运行了 `export PATH=/opt/xinghuo/bin`，常用命令全部变成 `command not found`。不用慌：关掉终端重新打开，PATH 就恢复了。如果是写进 `~/.bashrc` 改坏的，用完整路径打开编辑器修改：`/usr/bin/nano ~/.bashrc`。

!!! cert "证书考点 · HCIA-openEuler · 命令行基础"
    命令格式、`man` 和 `--help`、绝对路径与相对路径、`pwd`/`cd`/`ls` 的常用选项、Tab 补全和历史命令属于“命令行基础”部分。详见[证书考点对照](../../certificate.md)。

## 2.9 本章常见问题对照 { #29 }

| 现象 | 原因 | 解决 |
|---|---|---|
| `xxx: command not found` | 命令名拼错，或软件没装，或程序所在目录不在 PATH 里 | 检查拼写（用 Tab 补全）；用 `which` 查；用完整路径运行或把目录加入 PATH |
| `No such file or directory` | 路径写错，或文件真的不存在 | 用 `pwd` 确认自己在哪；用 `ls` 看看目标在不在；用 Tab 补全路径 |
| `invalid option` | 选项写错或大小写错 | 运行 `命令 --help` 查正确写法 |
| 在 man 手册里出不来 | 不知道退出键 | 按 `q` |
| 命令行出现 `>`，怎么输入都不执行 | 有一个引号没有配对，bash 在等你输完 | 按 ++ctrl+c++ 放弃这一行，重新输入 |
| `ls` 看不到 `.bashrc` | 它是隐藏文件 | 用 `ls -a` |
| `cd` 进不去带空格的目录，如 `my dir` | 空格被当成了分隔符 | 用引号 `cd "my dir"`，或用 Tab 补全（会自动写成 `my\ dir`） |
| 定义的别名、改的 PATH 第二天没了 | 只对当前终端有效 | 写进 `~/.bashrc`，再 `source ~/.bashrc` |

## 2.10 AI 与 Linux：让 AI 帮你读命令 { #210 }

遇到看不懂的命令或报错，现在多了一个帮手：大语言模型（如 DeepSeek、通义千问、文心一言、ChatGPT 等）。你可以把命令或报错原文复制给它，请它用中文解释，例如：

> 请逐个解释这条 Linux 命令中每一部分的作用：`ls -lhtr /var/log`

AI 通常能把命令拆成命令名、选项和参数逐一说明，比翻英文手册快得多。openEuler 社区也推出了面向运维的智能助手 openEuler Intelligence，可以用自然语言提问、生成命令<sup class="cite">[[7]](#ref2-7)</sup>。

但是要记住三条规矩：

1. **先看懂，再执行。** AI 给的命令可能是错的，甚至是危险的（比如删除文件的命令）。每一条都要先弄清它做什么，不懂就再问、再查 man，绝不直接复制到服务器上运行。
2. **用 man 和 `--help` 核对。** AI 有时会“编”出不存在的选项，用本章学的帮助方法核实一下。
3. **不要把密码、密钥、服务器地址等敏感信息发给 AI。** 贴报错之前，先把里面的 IP 地址、用户名、密码删掉或换成假的。

本书后面每一章的“AI 与 Linux”都会遵守“先看懂再执行”这条原则。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 2-1 | ★ 必做 | 25 分钟 | 目录寻宝：用 cd、ls、pwd 找到藏起来的宝藏 |
    | 实验 2-2 | ★ 必做 | 25 分钟 | 自己查帮助：用 --help、man、tldr 回答 6 个问题 |
    | 实验 2-3 | ☆ 选做 | 15 分钟 | 打造顺手的命令行：别名和 PATH 写进 .bashrc |

    本章实验的运行结果都是编者在 Ubuntu 24.04 上实际运行得到的。时间、文件大小等数字以你自己的电脑为准。

### 实验 2-1 ★ 目录寻宝 { #2-1 }

**实验目的**

1. 熟练使用 `pwd`、`cd`、`ls` 在目录之间移动和查看；
2. 会用 `ls -a` 找隐藏目录，用 `ls -l` 比较文件大小；
3. 体会绝对路径和相对路径的区别。

**实验环境**：Ubuntu 24.04；或者[网页模拟终端](../../sims/terminal/index.md)的“目录寻宝（实验 2-1）”场景，两者的目录和文件完全一样。

**实验数据**：随书源码中的 `labs/ch02/make_treasure.sh`，运行后在家目录下生成 `xunbao` 目录。用网页模拟终端的同学不需要运行。

**实验步骤**

第一档 · 跑通：

1. **生成寻宝目录。** 把 `make_treasure.sh` 放到 Ubuntu 家目录下（WSL 用户可以在 Windows 文件管理器地址栏输入 `\\wsl$\Ubuntu-24.04\home\你的用户名`，把文件拖进去），然后运行：

    ```bash
    bash make_treasure.sh
    ```

    显示 `寻宝目录已生成：~/xunbao ……` 就成功了。

2. **进入寻宝目录，读说明。**

    ```text
    xiaoxu@xinghuo:~$ cd ~/xunbao
    xiaoxu@xinghuo:~/xunbao$ ls
    linshi  xinghuo  寻宝说明.txt
    xiaoxu@xinghuo:~/xunbao$ cat 寻宝说明.txt
    欢迎来到目录寻宝！
    第一条线索：宝藏在 xinghuo 目录下面某个地方。
    先 cd xinghuo，再用 ls 看看有什么。
    ```

3. **按线索往下走。** 每进入一个目录，先 `ls` 看看有什么，有 `.txt` 文件就用 `cat` 读出来。线索会告诉你下一步怎么做。（提示：`projects` 里用普通的 `ls` 只能看到 `readme.txt`。）
4. **找到宝藏。** 在最后一层目录里运行 `ls -l`，找出最大的文件，用 `cat` 读出宝藏口令，再用 `pwd` 记下它所在目录的绝对路径。

**运行结果**（最后一层的情况）

```text
xiaoxu@xinghuo:~/xunbao/xinghuo/projects/.hidden/2026/11$ ls -l
total 8
-rw-rw-r-- 1 xiaoxu xiaoxu 294 Nov  1 10:08 baozang.txt
-rw-rw-r-- 1 xiaoxu xiaoxu   0 Nov  1 10:08 kong.txt
-rw-rw-r-- 1 xiaoxu xiaoxu  56 Nov  1 10:08 线索3.txt
xiaoxu@xinghuo:~/xunbao/xinghuo/projects/.hidden/2026/11$ pwd
/home/xiaoxu/xunbao/xinghuo/projects/.hidden/2026/11
```

第二档 · 改一改：

1. 在宝藏所在的目录里，**只用一条 `cd` 命令**，分别用相对路径和绝对路径回到 `~/xunbao/linshi`，写下这两条命令。
2. 回到 `~/xunbao`，运行 `ls -R`，看看为什么列出的结果里没有 `.hidden` 下的内容；再试试 `ls -aR`。
3. 用 `cd -` 在 `~/xunbao/linshi` 和宝藏目录之间来回切换两次。

第三档 · 挑战（选做）：不进入任何目录，在家目录下用**一条命令**读出宝藏口令（提示：`cat` 的参数可以是一个很长的路径，记得用 Tab 补全）。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 宝藏口令 | |
| 宝藏所在目录的绝对路径 | |
| 找到隐藏目录用的命令 | |
| 从宝藏目录到 `linshi` 的相对路径 `cd` 命令 | |
| 从宝藏目录到 `linshi` 的绝对路径 `cd` 命令 | |
| `ls -R` 和 `ls -aR` 的区别 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `bash: make_treasure.sh: No such file or directory` | 脚本不在当前目录 | 用 `ls` 确认脚本在哪里，先 `cd` 过去，或写出脚本的完整路径 |
| 中文文件名显示成 `'\345\257\273...'` | 终端编码不是 UTF-8 | 运行 `export LANG=C.UTF-8` 后再试 |
| `cd 寻宝说明.txt` 报 `Not a directory` | `cd` 只能进入目录，不能“进入”文件 | 文件用 `cat` 读 |
| 进入 `projects` 后找不到下一步 | 下一层是隐藏目录 | 用 `ls -a` |

**思考与练习**

1. 第二档第 1 题中，相对路径和绝对路径哪个更短？如果你在家目录，哪个更短？由此总结什么时候用相对路径方便，什么时候用绝对路径方便。
2. 为什么把配置文件做成隐藏文件是个好设计？

**实验报告要求**：提交实验记录表，附找到宝藏时 `cat baozang.txt` 和 `pwd` 的截图。

### 实验 2-2 ★ 自己查帮助 { #2-2 }

**实验目的**

1. 会用 `--help`、`man`、`tldr`、`help` 四种方法查命令用法；
2. 会在 man 手册里翻页、搜索和退出；
3. 养成“不会就查”的习惯。

**实验环境**：Ubuntu 24.04（需要联网安装 tldr）。网页模拟终端支持 `--help` 和 `man` 的部分内容，可以完成第 1、2、5、6 题。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：用本章学的帮助方法回答下面 6 个问题，每题写出**你用的帮助命令**和**答案**。

1. `ls` 的哪个选项可以按文件大小排序？（提示：`ls --help`，或在 `man ls` 里输入 `/size` 搜索）
2. `date` 怎样只显示年月日，比如 `2026-11-01`？（提示：`tldr -L zh date`，或 `man date` 里找 `%F`）
3. `/etc/passwd` 文件每一行有几个字段，用什么符号分隔？（提示：`man 5 passwd`）
4. `history` 是内置命令还是独立程序？怎样只显示最近 5 条历史？（提示：`type history`、`help history`）
5. `man` 手册第 8 章放的是什么命令？（提示：`man man`，搜索 `8`）
6. `uname` 的哪个选项显示操作系统名称（如 `GNU/Linux`）？

参考操作（第 4 题）：

```text
xiaoxu@xinghuo:~$ type history
history is a shell builtin
xiaoxu@xinghuo:~$ help history | head -3
history: history [-c] [-d offset] [n] or history -anrw [filename] or history -ps arg [arg...]
    Display or manipulate the history list.

```

格式里的 `[n]` 就是要显示的条数，所以 `history 5` 只显示最近 5 条。

第二档 · 改一改：用第一档查到的方法，实际运行一遍：`ls -lS /var/log`、`date +%F`、`history 5`、`uname -o`，看看结果是否和你预想的一样。

第三档 · 挑战（选做）：`man -k` 可以按关键词搜索手册（和 `apropos` 相同）。运行 `man -k directory | head`，找一找还有哪些和目录有关的命令；再挑一个你没见过的，用 `tldr -L zh` 看看它的中文例子。

**实验记录表**

| 题号 | 用的帮助命令 | 答案 |
|---|---|---|
| 1 | | |
| 2 | | |
| 3 | | |
| 4 | | |
| 5 | | |
| 6 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `No manual entry for cd` | `cd` 是内置命令，没有单独的 man 手册 | 用 `help cd` |
| `tldr` 显示 `No tldr entry` 或页面不存在 | 还没下载例子库 | 先运行 `tldr --update`；不能联网时用网页版 |
| `tldr -L zh` 显示英文 | 这条命令还没有中文页面 | 看英文例子，或请 AI 翻译 |
| man 手册里中文乱码或全是英文 | Ubuntu 默认只装英文手册 | 正常现象，英文手册最准确；看不懂的词可以查词典 |

**思考与练习**

1. 四种帮助方法各有什么优缺点？你最常用哪一种？
2. 第 3 题的答案说明，man 手册不仅能查命令，还能查什么？

**实验报告要求**：提交填好的记录表，附 `man 5 passwd` 和 `tldr -L zh date` 的截图各一张。

### 实验 2-3 ☆ 打造顺手的命令行 { #2-3 }

**实验目的**

1. 会定义和删除别名，会把别名写进 `~/.bashrc` 永久保存；
2. 会把一个目录加入 PATH，理解 `source` 的作用。

**实验环境**：Ubuntu 24.04。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：

1. **临时定义别名并测试。**

    ```bash
    alias cdlog='cd /var/log'
    cdlog
    pwd
    ```

    `pwd` 应显示 `/var/log`。关掉终端再打开，输入 `cdlog`，会报 `cdlog: command not found`，说明临时别名已经没了。

2. **把别名写进 `~/.bashrc`。** 下面的命令把一行文字追加到 `~/.bashrc` 的末尾（`>>` 表示追加，第 4 章会讲）：

    ```bash
    echo "alias cdlog='cd /var/log'" >> ~/.bashrc
    tail -3 ~/.bashrc
    source ~/.bashrc
    cdlog && pwd
    ```

    `tail -3` 显示文件最后 3 行，你应该能看到刚加的那一行。**注意是两个大于号 `>>`**，写成一个 `>` 会把整个 `.bashrc` 覆盖掉！

3. **重开终端验证。** 关掉终端再打开，输入 `cdlog`，这次应该能用了。

第二档 · 改一改：

1. 再加一个别名 `myip`，代表 `hostname -I`（显示本机 IP 地址，第 9 章会讲），写进 `~/.bashrc` 并验证。
2. 新建目录 `~/bin`（`mkdir ~/bin`），然后运行 `echo $PATH`，看看 `~/bin` 是不是已经自动加入了 PATH（Ubuntu 的 `~/.profile` 会在**重新登录后**自动把存在的 `~/bin` 加进 PATH，所以可能要关掉终端重开才能看到）。

第三档 · 挑战（选做）：用 `type cdlog` 和 `alias` 确认别名生效；然后想一想，如果定义 `alias ls='ls -l'`，以后输入 `ls` 会发生什么？怎样临时运行原始的 `ls`？（提示：试试 `\ls` 或 `command ls`。）

**运行结果**（第一档第 2 步）

```text
xiaoxu@xinghuo:~$ echo "alias cdlog='cd /var/log'" >> ~/.bashrc
xiaoxu@xinghuo:~$ tail -3 ~/.bashrc
  fi
fi
alias cdlog='cd /var/log'
xiaoxu@xinghuo:~$ source ~/.bashrc
xiaoxu@xinghuo:~$ cdlog && pwd
/var/log
```

前两行 `fi` 是 `.bashrc` 原来的最后两行，第三行是刚加的别名。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 写进 `~/.bashrc` 的两行别名 | |
| `source ~/.bashrc` 的作用 | |
| `~/bin` 是否在 PATH 中，在第几个位置 | |
| `alias ls='ls -l'` 后怎样运行原始的 `ls` | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `bash: alias: cdlog: not found` 和 `bash: alias: =: not found` | 等号两边加了空格，bash 把 `cdlog`、`=`、`cd /var/log` 当成三个要查询的别名 | 写成 `alias cdlog='cd /var/log'` |
| 打开终端时报 ``bash: /home/xiaoxu/.bashrc: line 118: unexpected EOF while looking for matching `''`` | 写入的那一行引号不配对 | 用 `nano ~/.bashrc` 打开，修改最后一行 |
| `.bashrc` 被清空了，提示符变成 `bash-5.2$` | 把 `>>` 写成了 `>` | 运行 `cp /etc/skel/.bashrc ~/` 恢复默认的 `.bashrc`，重开终端 |

**思考与练习**

1. 为什么说“别名和 PATH 写进 `~/.bashrc` 只影响你自己，不影响其他用户”？
2. 老马的服务器上有一个别名 `alias rm='rm -i'`，你觉得它有什么作用？（提示：`rm --help` 查 `-i`。）

**实验报告要求**：提交记录表和 `tail -3 ~/.bashrc` 的截图。

## 本章小结

- 服务器以**命令行**为主：省资源、远程流畅、能批量处理、能记录和重复。**终端**是窗口，**Shell** 是命令解释器，Ubuntu 和 openEuler 默认的 Shell 都是 **bash**。
- 命令格式：**命令名 [选项] [参数]**，三部分用空格隔开，区分大小写。选项有短选项（`-a`）和长选项（`--all`），短选项可以合并（`-lah`）。
- 三类常见报错：`command not found`（命令名错或没装）、`No such file or directory`（参数里的路径错）、`invalid option`（选项错）。
- 四种帮助：`--help` 快速查选项，`man` 看完整手册（空格翻页、`/` 搜索、`q` 退出；1 用户命令、5 文件格式、8 管理命令），`tldr` 看中文例子，`help` 查**内置命令**；`type` 判断命令类型。
- Linux 只有一棵目录树，从**根目录** `/` 开始。`/etc` 配置、`/home` 家目录、`/var/log` 日志、`/tmp` 临时、`/usr/bin` 命令。**家目录**写作 `~`。**绝对路径**以 `/` 开头，**相对路径**从当前目录出发，`.` 当前目录，`..` 上一级。
- `pwd` 显示工作目录；`cd` 切换目录（`cd`、`cd ~`、`cd ..`、`cd -`）；`ls` 列出内容（`-l` 长格式、`-a` 含**隐藏文件**、`-h` 易读大小、`-d` 目录本身、`-R` 递归）。
- 提效：**Tab 补全**、**命令历史**（↑、`history`、`!n`、Ctrl+R）、快捷键（Ctrl+C 中止、Ctrl+L 清屏）、**别名**（`alias`，写进 `~/.bashrc`）。
- **环境变量**用 `$名字` 取值；**PATH** 是 bash 查找命令的目录列表，`export PATH=$PATH:新目录` 添加目录，`which` 查命令位置。
- 用 AI 解释命令要“先看懂再执行”，用 man 核对，不发送敏感信息。

```mermaid
mindmap
  root((第 2 章<br/>命令行入门))
    命令行
      终端 Shell bash
      优点 省资源 可批量
    命令格式
      命令名 选项 参数
      短选项 长选项
      区分大小写
    看懂报错
      command not found
      No such file
      invalid option
    查帮助
      --help
      man 章节 1 5 8
      tldr 中文例子
      help 和 type
    目录树与路径
      根目录 /
      家目录 ~
      绝对路径 相对路径
      . 和 ..
    pwd cd ls
      cd - 和 cd ..
      ls -l -a -h -d -R
      隐藏文件
    提效
      Tab 补全
      命令历史
      别名 .bashrc
      PATH 环境变量
```

**下一章预告**

现在你能在目录树里自由走动了，但还只是“看”。下一章开始“动手”：新建目录和文件（`mkdir`、`touch`），复制、移动、重命名、删除（`cp`、`mv`、`rm`），查看文件内容（`cat`、`less`、`head`、`tail`），用 `find` 找文件，再学会用 `vim` 编辑配置文件。老马的下一个任务是：给星火小组的项目建一套规范的目录结构。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref2-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref2-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">经典的命令行入门书（中文版名为《Linux 命令行大全》），第 1～5 章讲 Shell、目录导航、帮助和命令类型，与本章内容对应，作者网站提供免费电子版。</span>

**标准与官方文档**

- <span id="ref2-2"></span>[2] Free Software Foundation. GNU Bash Reference Manual[EB/OL]. [2026-11-01]. <https://www.gnu.org/software/bash/manual/bash.html>.
    <span class="ref-note">bash 官方手册，内置命令、别名、环境变量和命令历史的权威说明，对应 2.1.2、2.4.4、2.7、2.8 节。</span>
- <span id="ref2-3"></span>[3] The Linux Foundation. Filesystem Hierarchy Standard, Version 3.0[S/OL]. (2015-06-03)[2026-11-01]. <https://refspecs.linuxfoundation.org/FHS_3.0/fhs/index.html>.
    <span class="ref-note">文件系统层次标准，规定了 /etc、/var、/usr、/opt 等目录的用途，对应 2.5.1 节。</span>
- <span id="ref2-6"></span>[6] The Open Group. POSIX.1-2024: Utility Conventions[S/OL]. [2026-11-01]. <https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap12.html>.
    <span class="ref-note">POSIX 标准中关于命令行“命令名 [选项] [参数]”格式和选项写法的约定，对应 2.2 节。</span>

**在线资源**

- <span id="ref2-4"></span>[4] tldr-pages 社区. tldr-pages: Collaborative cheatsheets for console commands[EB/OL]. [2026-11-01]. <https://github.com/tldr-pages/tldr>.
    <span class="ref-note">tldr 项目的主页，所有例子页面以开源方式维护，包括中文翻译，对应 2.4.3 节。</span>
- <span id="ref2-5"></span>[5] KERRISK M. man(1) — Linux manual page[EB/OL]. [2026-11-01]. <https://man7.org/linux/man-pages/man1/man.1.html>.
    <span class="ref-note">man 命令本身的手册，列出了手册各章节的编号和含义，对应 2.4.2 节。</span>
- <span id="ref2-7"></span>[7] openEuler 社区. openEuler Intelligence（euler-copilot-framework）[EB/OL]. [2026-11-01]. <https://gitcode.com/openeuler/euler-copilot-framework>.
    <span class="ref-note">openEuler 智能运维助手的开源仓库，对应 2.10 节。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="B" markdown>

**1.** 在命令 `ls -l /etc` 中，`-l` 是（　　）。

- A. 命令名
- B. 选项
- C. 参数
- D. 路径

</div>

??? tip "答案与解析"
    **答案：B**

    命令格式是“命令名 [选项] [参数]”。`ls` 是命令名，以减号开头的 `-l` 是选项，`/etc` 是参数。

    考查：命令格式 · 认知层次：理解 · [回看 2.2.1](#221)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**2.** 下列路径中，属于绝对路径的是（　　）。

- A. `log/nginx`
- B. `../www`
- C. `/var/log`
- D. `./a.txt`

</div>

??? tip "答案与解析"
    **答案：C**

    以 `/` 开头的是绝对路径。其他三个都从当前目录出发，是相对路径。

    考查：绝对路径与相对路径 · 认知层次：理解 · [回看 2.5.3](#253)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**3.** 当前目录是 `/var/log/nginx`，执行 `cd ../..` 后，当前目录是（　　）。

- A. `/var`
- B. `/var/log`
- C. `/`
- D. `/var/log/nginx/../..`

</div>

??? tip "答案与解析"
    **答案：A**

    每个 `..` 向上一级：`/var/log/nginx` → `/var/log` → `/var`。

    考查：相对路径 · 认知层次：应用 · [回看 2.6.2](#262)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**4.** 运行 `pyhton3` 后显示 `Command 'pyhton3' not found`，最可能的原因是（　　）。

- A. 没有权限
- B. 文件不存在
- C. 选项写错了
- D. 命令名拼错了

</div>

??? tip "答案与解析"
    **答案：D**

    `command not found` 表示 bash 找不到这个命令。`pyhton3` 是 `python3` 的拼写错误，Ubuntu 还会提示 `did you mean: command 'python3'`。

    考查：看懂报错 · 认知层次：应用 · [回看 2.3.1](#231)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**5.** 在 man 手册中，退出手册的按键是（　　）。

- A. ++esc++
- B. `q`
- C. ++ctrl+z++
- D. `exit`

</div>

??? tip "答案与解析"
    **答案：B**

    man 手册中按 `q`（quit）退出，按空格翻页，按 `/` 搜索。

    考查：man 的使用 · 认知层次：记忆 · [回看 2.4.2](#242)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**6.** 要查看 `/etc/passwd` 文件的格式说明，应该运行（　　）。

- A. `man passwd`
- B. `passwd --help`
- C. `man 5 passwd`
- D. `help passwd`

</div>

??? tip "答案与解析"
    **答案：C**

    man 手册第 5 章是配置文件的格式。`man passwd` 默认打开第 1 章，是改密码的 `passwd` 命令；`passwd --help` 也是命令的帮助；`help` 只能查 bash 内置命令。

    考查：man 手册的章节 · 认知层次：应用 · [回看 2.4.2](#242)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**7.** 要显示当前目录中包括隐藏文件在内的所有文件，应使用（　　）。

- A. `ls -a`
- B. `ls -l`
- C. `ls -h`
- D. `ls -d`

</div>

??? tip "答案与解析"
    **答案：A**

    `-a`（all）显示以 `.` 开头的隐藏文件；`-l` 是长格式，`-h` 是易读的大小，`-d` 显示目录本身。

    考查：ls 的选项 · 认知层次：记忆 · [回看 2.6.3](#263)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**8.** 运行 `type cd` 显示 `cd is a shell builtin`，要查看 `cd` 的帮助，应使用（　　）。

- A. `man cd`
- B. `cd --help`
- C. `tldr cd`
- D. `help cd`

</div>

??? tip "答案与解析"
    **答案：D**

    `shell builtin` 表示 bash 内置命令，用 `help` 查。Ubuntu 上 `man cd` 没有手册。

    考查：内置命令的帮助 · 认知层次：应用 · [回看 2.4.4](#244)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**9.** 执行 `export PATH=$PATH:/opt/xinghuo/bin` 的作用是（　　）。

- A. 把当前目录切换到 `/opt/xinghuo/bin`
- B. 把 `/opt/xinghuo/bin` 加到命令查找路径的末尾
- C. 用 `/opt/xinghuo/bin` 替换原来的 PATH
- D. 永久修改所有用户的 PATH

</div>

??? tip "答案与解析"
    **答案：B**

    新的 PATH 等于原来的 PATH 加上冒号和新目录。C 错，`$PATH:` 保留了原来的目录；D 错，`export` 只对当前终端有效，也只影响当前用户。

    考查：PATH 环境变量 · 认知层次：理解 · [回看 2.8.2](#282)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** 下列命令中，执行后一定会回到当前用户家目录的有（　　）。

- A. `cd`
- B. `cd ~`
- C. `cd ..`
- D. `cd $HOME`

</div>

??? tip "答案与解析"
    **答案：ABD**

    `cd` 不带参数、`cd ~`、`cd $HOME` 都回家目录。`cd ..` 是上一级目录，只有当前恰好在家目录的下一级时才会回到家目录。

    考查：cd 的用法 · 认知层次：应用 · [回看 2.6.2](#262)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="AC" markdown>

**11.** 与 `ls -l -a -h` 效果相同的有（　　）。

- A. `ls -lah`
- B. `ls -l-a-h`
- C. `ls -hal`
- D. `ls - lah`

</div>

??? tip "答案与解析"
    **答案：AC**

    多个短选项可以合并在一个减号后面，字母顺序一般不影响结果。B 中 `-l-a-h` 里的第二个减号被当成了选项字母，报错 `ls: invalid option -- '-'`；D 中减号后面多了空格。

    考查：选项的写法 · 认知层次：应用 · [回看 2.2.2](#222)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABCD" markdown>

**12.** 下列方法中，可以查到命令用法的有（　　）。

- A. `命令 --help`
- B. `man 命令`
- C. `tldr 命令`
- D. 向 AI 提问后，再用 man 手册核对

</div>

??? tip "答案与解析"
    **答案：ABCD**

    四种都可以。AI 给出的答案可能有错，要用 man 或 `--help` 核对后再执行。

    考查：查帮助的方法 · 认知层次：理解 · [回看 2.4](#24)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BCD" markdown>

**13.** 关于 Linux 目录树，下列说法正确的有（　　）。

- A. 每块硬盘有自己的盘符，如 C:、D:
- B. 所有文件都在以 `/` 为根的一棵树上
- C. 配置文件一般放在 `/etc`
- D. 日志一般放在 `/var/log`

</div>

??? tip "答案与解析"
    **答案：BCD**

    Linux 没有盘符，所有设备都挂在同一棵目录树上。`/etc` 放配置，`/var/log` 放日志。

    考查：目录树 · 认知层次：记忆 · [回看 2.5.1](#251)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** Linux 的命令不区分大小写，`LS` 和 `ls` 效果相同。

</div>

??? tip "答案与解析"
    **答案：×**

    Linux 的命令、选项和文件名都区分大小写，`LS` 会报 `command not found`。

    考查：区分大小写 · 认知层次：记忆 · [回看 2.2.3](#223)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** `cd -` 可以回到上一次所在的目录。

</div>

??? tip "答案与解析"
    **答案：√**

    `cd -` 切换到上一次所在的目录，并显示这个目录的路径。

    考查：cd 的用法 · 认知层次：记忆 · [回看 2.6.2](#262)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** 在终端里直接用 `alias` 定义的别名，关闭终端后重新打开仍然有效。

</div>

??? tip "答案与解析"
    **答案：×**

    直接定义的别名只对当前终端有效。要永久生效，需要写进 `~/.bashrc`。

    考查：别名 · 认知层次：理解 · [回看 2.7.4](#274)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** 文件名以 `.` 开头的文件是隐藏文件，`ls` 默认不显示。

</div>

??? tip "答案与解析"
    **答案：√**

    隐藏文件多为配置文件，要用 `ls -a` 才能看到。

    考查：隐藏文件 · 认知层次：记忆 · [回看 2.6.4](#264)
    { .quiz-meta }

**四、简答题**

**18.** 解释 `ls -l` 输出的这一行中每一列的含义：`-rw-r--r-- 1 root root 1.2K Nov  1 09:53 /etc/passwd`。

??? tip "答案与解析"
    **参考答案：** 第 1 列 `-rw-r--r--`：第一个字符 `-` 表示普通文件，后 9 个字符是权限；第 2 列 `1` 是链接数；第 3 列 `root` 是所有者；第 4 列 `root` 是所属组；第 5 列 `1.2K` 是文件大小（使用了 `-h` 选项）；第 6 列 `Nov  1 09:53` 是最后修改时间；第 7 列 `/etc/passwd` 是文件名。

    考查：ls -l 的输出 · 认知层次：理解 · [回看 2.6.4](#264)
    { .quiz-meta }

**19.** 同事写了一个小工具放在 `/opt/tools/bin/check`，你输入 `check` 时提示 `check: command not found`。请说明原因，并给出两种解决办法。

??? tip "答案与解析"
    **参考答案：** 原因是 `/opt/tools/bin` 不在 PATH 环境变量里，bash 在 PATH 列出的目录中找不到 `check`。办法一：用完整路径运行 `/opt/tools/bin/check`；办法二：运行 `export PATH=$PATH:/opt/tools/bin` 把目录加入 PATH，之后直接输入 `check`。如果想永久生效，把这条 `export` 写进 `~/.bashrc` 并 `source ~/.bashrc`。

    考查：PATH 环境变量 · 认知层次：应用 · [回看 2.8.2](#282)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成：① 用绝对路径进入 `/usr/share/doc`，用 `pwd` 确认；② 用相对路径进入 `/usr/bin`；③ 用一条命令回到家目录；④ 用 `ls` 的选项查看家目录中的隐藏文件和它们的大小（易读格式）；⑤ 用 `cd -` 回到 `/usr/bin`。写出每一步的命令。

??? tip "答案与解析"
    **参考做法：** ① `cd /usr/share/doc`，`pwd` 显示 `/usr/share/doc`；② `cd ../../bin`（从 `/usr/share/doc` 上两级到 `/usr`，再进入 `bin`）；③ `cd`（或 `cd ~`）；④ `ls -lah`（或 `ls -alh`）；⑤ `cd -`，会显示 `/usr/bin`。

    考查：pwd、cd、ls 的综合使用 · 认知层次：应用 · [回看 2.6](#26)
    { .quiz-meta }
