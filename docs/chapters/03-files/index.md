---
title: 第 3 章 文件与目录管理
description: 认识 Linux 目录结构和“一切皆文件”，学会新建、复制、移动、删除文件和目录，用通配符批量处理，查看文件内容，用 find 查找，理解硬链接与软链接，用 tar 打包压缩
---

# 第 3 章 文件与目录管理

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 实验 1 学时（本章共 3 个实验，★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **说出** Linux 主要目录（`/etc`、`/var`、`/usr`、`/home`、`/tmp`、`/opt`、`/dev`、`/proc` 等）的用途，**解释**“一切皆文件”（记忆、理解）；
2. **会用** `mkdir`、`touch`、`cp`、`mv`、`rm` 新建、复制、移动、改名和删除文件与目录，并能安全地使用 `rm`（应用）；
3. **会用**通配符 `*`、`?`、`[ ]` 一次处理一批文件（应用）；
4. **会用** `cat`、`less`、`head`、`tail`、`wc`、`file` 查看文件，**会用** `find` 按名字、类型、大小、时间查找文件（应用）；
5. **比较**硬链接和软链接，**会用** `tar` 打包压缩和解压（分析、应用）。

!!! info "先修要求"
    学完第 2 章，会用 `pwd`、`cd`、`ls` 在目录间移动，分得清绝对路径和相对路径。本章的例子都在家目录下操作，不会影响系统。

??? abstract "本章概念清单（8 个，点击查看定义和例子）"
    1. [FHS](../../appendix/glossary.md#g-FHS)
    2. [一切皆文件](../../appendix/glossary.md#g-一切皆文件)
    3. [通配符](../../appendix/glossary.md#g-通配符)
    4. [inode](../../appendix/glossary.md#g-inode)
    5. [硬链接](../../appendix/glossary.md#g-硬链接)
    6. [软链接](../../appendix/glossary.md#g-软链接)
    7. [打包](../../appendix/glossary.md#g-打包)
    8. [压缩](../../appendix/glossary.md#g-压缩)

## 情景导入

小许完成了老马的第一个任务。第二周，方组长把他拉进星火小组的服务器：“大家这段时间把代码、数据、模型、日志全扔在家目录里了，你看看。”

小许运行 `ls -l`，屏幕上滚出一长串：`train.py`、`model_v2.pkl`、`reviews_2026.csv`、`train_1030.log`、`截图1.png`……十几个文件挤在一起，哪个是最新的模型、哪个日志还有用，谁也说不清。

“给项目建一套规范的目录，”方组长说，“代码、数据、模型、日志、文档分开放。整理完以后，把最近一周改过的大文件打个包备份一下。还有，模型每次升级都要改配置里的路径，太麻烦，你想想有没有更好的办法。”

这一章，小许要学会在 Linux 里“整理文件柜”：建目录、搬文件、找文件、打包，最后用一个“软链接”解决切换模型版本的问题。

## 3.1 Linux 目录结构 { #31 }

### 3.1.1 目录结构标准 FHS { #311 }

第 2 章已经知道，Linux 所有的文件都在以 `/` 为根的一棵目录树上。哪个目录放什么，不是各个发行版随便定的，而是遵循一个共同的标准：**文件系统层次标准**（Filesystem Hierarchy Standard，[**FHS**](../../appendix/glossary.md#g-FHS "文件系统层次标准，规定 Linux 根目录下各目录的名称和用途"){ .term }）<sup class="cite">[[1]](#ref3-1)</sup>。正因为有了它，你在 Ubuntu 上学会“配置文件在 `/etc`，日志在 `/var/log`”，到了 openEuler 上也一样适用。

把整台服务器想象成一个公司的**文件柜**，每个抽屉都贴着固定的标签：

| 目录 | 放什么 | 文件柜的比喻 | 普通用户能改吗 |
|---|---|---|---|
| `/bin`、`/sbin` | 基本命令和管理命令（Ubuntu 中已指向 `/usr/bin`、`/usr/sbin`） | 常用工具箱 | 不能 |
| `/boot` | 内核和启动文件 | 开机钥匙 | 不能 |
| `/etc` | 系统和软件的配置文件 | 规章制度 | 不能（要 sudo） |
| `/home` | 普通用户的家目录 | 员工的个人抽屉 | 只能改自己的 |
| `/root` | root 的家目录 | 总经理的抽屉 | 不能 |
| `/usr` | 系统软件、命令、库、文档 | 公司的工具仓库 | 不能 |
| `/opt` | 第三方大型软件 | 外包团队的柜子 | 不能（要 sudo） |
| `/var` | 经常变化的数据：日志、缓存、网站文件 | 流水账 | 大部分不能 |
| `/tmp` | 临时文件，重启后可能清空 | 草稿纸 | 能 |
| `/mnt`、`/media` | 挂载硬盘、U 盘的位置 | 临时借来的柜子 | 看情况 |
| `/dev` | 设备文件 | 设备登记表 | 不能 |
| `/proc`、`/sys` | 内核实时生成的系统信息 | 实时仪表盘 | 只能读 |

!!! warning "考点"
    FHS 各目录的用途是闭卷考试和 HCIA 的必考内容。最常考：`/etc` 配置文件，`/var/log` 日志，`/home` 用户家目录，`/root` 管理员家目录，`/tmp` 临时文件，`/dev` 设备文件，`/proc` 进程和内核信息，`/boot` 启动文件，`/usr` 系统软件。

在 Ubuntu 24.04 里看 `/bin`，会发现它只是一个链接：

```text
xiaoxu@xinghuo:~$ ls -l /bin
lrwxrwxrwx 1 root root 7 Apr 22  2024 /bin -> usr/bin
```

`->` 表示 `/bin` 指向 `usr/bin`，访问 `/bin/ls` 其实就是访问 `/usr/bin/ls`。这叫“软链接”，3.6 节专门讲。openEuler 也是这样。

### 3.1.2 一切皆文件 { #312 }

Linux 继承了 Unix 的一个重要思想：[**一切皆文件**](../../appendix/glossary.md#g-一切皆文件 "Unix/Linux 的设计思想：普通文件、目录、硬件设备、系统信息都以文件的形式出现在目录树上"){ .term }。不仅文本、图片是文件，硬盘、键盘、终端，甚至系统的运行状态，都表现为目录树上的一个“文件”，可以用 `ls`、`cat` 这些普通命令来查看：

```text
xiaoxu@xinghuo:~$ head -3 /proc/meminfo
MemTotal:       16477352 kB
MemFree:        15153492 kB
MemAvailable:   15727968 kB
xiaoxu@xinghuo:~$ ls -l /dev/null
crw-rw-rw- 1 root root 1, 3 Nov  1 09:51 /dev/null
```

`/proc/meminfo` 不在硬盘上，是内核每次被读取时实时生成的内存信息（数字以你的电脑为准）。`/dev/null` 是一个特殊的设备文件，类型 `c` 表示字符设备，写进去的任何东西都会消失，所以叫“黑洞”，第 4 章会经常用到它。第一块硬盘在虚拟机里一般是 `/dev/sda`，第 8 章分区时会用到。

下面的动画把常用目录画成一张地图。点击每个目录看它的用途和典型文件，再玩一玩“归位”小游戏。

<iframe class="sim-frame" src="../../sims/fhs-map/main.html" height="600" loading="lazy" title="目录结构地图"></iframe>

动画：目录结构地图。点击目录看用途、典型文件和普通用户能否修改；“归位小游戏”给出一个文件，点它应该在的目录。
{ .sim-caption }

## 3.2 新建与删除 { #32 }

本章的例子都用随书源码里的 `labs/ch03/make_messy.sh` 生成：在家目录下放 15 个乱放的文件和一份整理要求，和星火小组服务器上的情况一样。你可以跟着一起敲（实验 3-1 有完整步骤）。

### 3.2.1 `mkdir`：建目录 { #321 }

`mkdir`（make directory）新建目录，参数可以写多个：

```text
xiaoxu@xinghuo:~$ mkdir xinghuo/code
mkdir: cannot create directory ‘xinghuo/code’: No such file or directory
xiaoxu@xinghuo:~$ mkdir xinghuo
xiaoxu@xinghuo:~$ mkdir xinghuo/code xinghuo/data
xiaoxu@xinghuo:~$ ls xinghuo
code  data
```

第一条报错了：要建 `xinghuo/code`，它的上一级 `xinghuo` 必须先存在。加上 `-p`（parents）选项，会把路径上缺少的目录一次全部建好；再配合**花括号**，一条命令就能建好整个项目结构：

```text
xiaoxu@xinghuo:~$ mkdir -p xinghuo/{code,data,models,logs,docs}
xiaoxu@xinghuo:~$ ls -F xinghuo
code/  data/  docs/  logs/  models/
```

`xinghuo/{code,data,models,logs,docs}` 会被 bash 展开成 `xinghuo/code xinghuo/data xinghuo/models xinghuo/logs xinghuo/docs` 五个参数。注意花括号里用**逗号**隔开，**不能有空格**。`-p` 还有一个好处：目录已经存在时不报错，所以写在脚本里很安全。

### 3.2.2 `touch`：建空文件 { #322 }

`touch` 原本的作用是“摸一下”文件，把它的修改时间改成现在；如果文件不存在，就新建一个**空文件**：

```text
xiaoxu@xinghuo:~/xinghuo$ touch docs/部署说明.md
xiaoxu@xinghuo:~/xinghuo$ ls -l docs/部署说明.md
-rw-rw-r-- 1 xiaoxu xiaoxu 0 Nov  1 10:18 docs/部署说明.md
xiaoxu@xinghuo:~/xinghuo$ touch -d "2026-11-01 08:00" docs/部署说明.md
xiaoxu@xinghuo:~/xinghuo$ ls -l docs/部署说明.md
-rw-rw-r-- 1 xiaoxu xiaoxu 0 Nov  1 08:00 docs/部署说明.md
```

大小是 0，说明是空文件。`-d` 选项可以把修改时间改成指定的时间，`make_messy.sh` 就是用它让文件看起来是“十几天前”改的，方便 3.7 节按时间查找。

### 3.2.3 `rmdir` 和 `rm`：删除 { #323 }

`rmdir` 只能删除**空目录**；`rm`（remove）删除文件，加 `-r`（recursive，递归）才能删除目录和里面的全部内容：

```text
xiaoxu@xinghuo:~/xinghuo$ rmdir code_bak
rmdir: failed to remove 'code_bak': Directory not empty
xiaoxu@xinghuo:~/xinghuo$ rm code_bak
rm: cannot remove 'code_bak': Is a directory
xiaoxu@xinghuo:~/xinghuo$ rm -i code/train_old.py
rm: remove regular file 'code/train_old.py'? n
xiaoxu@xinghuo:~/xinghuo$ rm -r code_bak
```

`-i`（interactive）每删一个文件都会先问你，输入 `y` 删除，`n` 保留。`-f`（force）正好相反：不提示、不报错，强制删除。

| 命令 | 作用 |
|---|---|
| `rm 文件` | 删除文件 |
| `rm -i 文件` | 删除前逐个确认 |
| `rm -r 目录` | 删除目录及其中的全部内容 |
| `rm -rf 目录` | 强制删除目录，不提示 |
| `rmdir 目录` | 只删除空目录 |

!!! danger "小心：rm 删除的文件不进回收站"
    Linux 命令行没有回收站，`rm` 删掉的文件**基本无法恢复**。`rm -rf` 更是不问一句就删光。三条保命规则：

    1. 删除前先用 `ls` 看一眼要删的是什么，比如先 `ls *.log` 再 `rm *.log`；
    2. 不确定时用 `rm -i`；
    3. **绝不**在 `rm -rf` 后面写 `/`、`~`、`*` 这种范围很大的参数，也不要在 root 身份下随手 `rm -rf`。一个多余的空格就可能酿成大祸：本想删除 `~/tmp/a`，写成了 `rm -rf ~ /tmp/a`（`~` 后面多了空格），结果会把你的整个家目录删光。

??? microvideo "思维工具微课｜rm -rf 之前，停一秒　2 分 51 秒"

    <video class="mv-video" controls preload="none" playsinline poster="../../assets/video/l2.jpg">
      <source src="../../assets/video/l2.mp4" type="video/mp4">
    </video>

    **这一集的思维工具：先留退路。** 什么时候用：删除、覆盖、批量改。第一问：错了能退回吗。第二问：退路试过吗。第三问：权限刚好够用吗。局限：留退路要花功夫。

    **看完选两件做：**

    - 玩一玩：在模拟终端里练删除。
    - 审一审 AI：让它写清理脚本并挑刺。
    - 想一想自己：哪次没留退路吃了亏。

    <p class="mv-note">本片配音和部分画面由 AI 生成。</p>

## 3.3 复制与移动 { #33 }

### 3.3.1 `cp`：复制 { #331 }

`cp`（copy）的格式是 `cp 源 目标`。目标是一个已存在的目录时，复制到这个目录里；否则就复制成目标这个名字。复制目录要加 `-r`：

```text
xiaoxu@xinghuo:~/xinghuo$ cp code/train.py code/train_bak.py
xiaoxu@xinghuo:~/xinghuo$ ls code
app.py  predict.py  train.py  train_bak.py  utils.py
xiaoxu@xinghuo:~/xinghuo$ cp code docs/
cp: -r not specified; omitting directory 'code'
xiaoxu@xinghuo:~/xinghuo$ cp -r code code_bak
xiaoxu@xinghuo:~/xinghuo$ ls
code  code_bak  data  docs  logs  models
```

如果目标文件已经存在，`cp` 会**直接覆盖**，不提示。怕覆盖错了，就加 `-i`，覆盖前会先问：

```text
xiaoxu@xinghuo:~/xinghuo$ cp -i code/train.py code/train_bak.py
cp: overwrite 'code/train_bak.py'?
```

### 3.3.2 `mv`：移动和改名 { #332 }

`mv`（move）的格式和 `cp` 一样。它有两个用途：

- 目标是一个目录：把文件**移动**进去，如 `mv *.py xinghuo/code/`；
- 目标是一个新名字：在原地**改名**，如 `mv code/train_bak.py code/train_old.py`。

Linux 没有单独的“改名”命令，改名就是用 `mv`。`mv` 移动目录不需要 `-r`；和 `cp` 一样，`mv -i` 在覆盖前会提示。

```text
xiaoxu@xinghuo:~/xinghuo$ mv code/train_bak.py code/train_old.py
xiaoxu@xinghuo:~/xinghuo$ ls code
app.py  predict.py  train.py  train_old.py  utils.py
```

!!! warning "考点"
    `cp` 复制目录要加 `-r`，`mv` 移动目录不用；`mv` 同时承担“移动”和“改名”两个功能；`cp -i`、`mv -i`、`rm -i` 的 `-i` 都表示“操作前确认”。

## 3.4 通配符：一次处理一批文件 { #34 }

方组长要求把 `.py` 文件都放进 `code`，一个个 `mv` 太慢了。[**通配符**](../../appendix/glossary.md#g-通配符 "在命令中匹配一批文件名的特殊字符，由 Shell 先展开再交给命令"){ .term }可以用一个模式匹配一批文件名：

| 通配符 | 含义 | 例子 | 匹配 |
|---|---|---|---|
| `*` | 任意多个任意字符（包括 0 个） | `*.log` | `app.log`、`train_1029.log` …… |
| `?` | 恰好一个任意字符 | `train_10??.log` | `train_1029.log`、`train_1030.log` |
| `[ ]` | 方括号中的任意一个字符 | `截图[12].png` | `截图1.png`、`截图2.png` |
| `[a-z]` | 一个范围中的任意一个字符 | `model_v[0-9].pkl` | `model_v1.pkl`、`model_v2.pkl` |

在 `make_messy.sh` 生成的文件上试一试：

```text
xiaoxu@xinghuo:~$ echo *.py
app.py predict.py train.py utils.py
xiaoxu@xinghuo:~$ ls *.log
app.log  train_1029.log  train_1030.log
xiaoxu@xinghuo:~$ ls train_10??.log
train_1029.log  train_1030.log
xiaoxu@xinghuo:~$ ls 截图[12].png
截图1.png  截图2.png
xiaoxu@xinghuo:~$ ls *.txt
stopwords.txt  整理要求.txt  笔记.txt
```

`echo *.py` 很能说明问题：通配符是由 **bash 先展开**成文件名列表，再交给命令的。`mv *.py xinghuo/code/` 实际执行的是 `mv app.py predict.py train.py utils.py xinghuo/code/`。所以用通配符删除文件之前，先用 `ls` 或 `echo` 看看它匹配到了哪些文件，是一个好习惯。

用通配符五条命令就能把 15 个文件归好类：

```text
xiaoxu@xinghuo:~$ mv *.py xinghuo/code/
xiaoxu@xinghuo:~$ mv *.csv stopwords.txt xinghuo/data/
xiaoxu@xinghuo:~$ mv *.pkl xinghuo/models/
xiaoxu@xinghuo:~$ mv *.log xinghuo/logs/
xiaoxu@xinghuo:~$ mv 笔记.txt 截图?.png 整理要求.txt xinghuo/docs/
xiaoxu@xinghuo:~$ tree xinghuo
xinghuo
├── code
│   ├── app.py
│   ├── predict.py
│   ├── train.py
│   └── utils.py
├── data
│   ├── reviews_2025.csv
│   ├── reviews_2026.csv
│   └── stopwords.txt
├── docs
│   ├── 截图1.png
│   ├── 截图2.png
│   ├── 整理要求.txt
│   └── 笔记.txt
├── logs
│   ├── app.log
│   ├── train_1029.log
│   └── train_1030.log
└── models
    ├── model_v1.pkl
    └── model_v2.pkl

6 directories, 16 files
```

`tree` 以树形显示目录结构，Ubuntu 默认没有装，运行 `sudo apt install tree` 安装。

!!! tip "通配符和花括号的区别"
    `*`、`?`、`[ ]` 只匹配**已经存在**的文件；花括号 `{a,b,c}` 不管文件存不存在，都会展开成几个词，所以 `mkdir -p xinghuo/{code,data}` 能用来新建目录，而 `mkdir xinghuo/*` 不行。另外，`*` 不匹配以点开头的隐藏文件。

## 3.5 查看文件内容 { #35 }

### 3.5.1 `cat`、`head`、`tail` { #351 }

`cat` 把文件的全部内容一次显示出来，适合看短文件：

```text
xiaoxu@xinghuo:~/xinghuo$ cat code/train.py
# train.py  星火小组 · 评论情感分析
print("train")
xiaoxu@xinghuo:~/xinghuo$ cat logs/app.log
2026-11-01 09:00:01 INFO 服务启动，监听 8000 端口
2026-11-01 09:05:12 ERROR 模型文件读取失败
```

数据文件有一万多行，用 `cat` 会刷屏。只想看开头几行用 `head`，只想看最后几行用 `tail`，`-n` 指定行数（不写默认 10 行）：

```text
xiaoxu@xinghuo:~/xinghuo$ head -n 3 data/reviews_2026.csv
text,label
这款耳机音质很好，佩戴也舒服，第1条好评,1
这款耳机音质很好，佩戴也舒服，第2条好评,1
xiaoxu@xinghuo:~/xinghuo$ tail -n 2 data/reviews_2026.csv
物流太慢了，包装也有破损，第18999条差评,0
这款耳机音质很好，佩戴也舒服，第19000条好评,1
```

`-n 3` 可以简写成 `-3`。`tail` 还有一个运维人员天天用的选项 `-f`（follow）：持续显示文件新增加的内容，用来“盯着”正在写入的日志，按 ++ctrl+c++ 退出。第 4 章会用它监视模型训练日志。

### 3.5.2 `less`：分页浏览 { #352 }

长文件用 `less` 打开，可以上下翻页、搜索，按键和第 2 章的 `man` 完全一样（`man` 其实就是用 `less` 显示的）：空格翻页、`b` 上翻、`/关键词` 搜索、`n` 下一个、`g` 回到开头、`G` 跳到末尾、`q` 退出。

```bash
less data/reviews_2026.csv
```

### 3.5.3 `wc` 和 `file` { #353 }

`wc`（word count）统计行数、单词数和字节数，`-l` 只统计行数：

```text
xiaoxu@xinghuo:~/xinghuo$ wc data/reviews_2026.csv
  19001   19001 1185907 data/reviews_2026.csv
xiaoxu@xinghuo:~/xinghuo$ wc -l data/*.csv
  24001 data/reviews_2025.csv
  19001 data/reviews_2026.csv
  43002 total
```

三个数字依次是行数、单词数（以空格分隔，中文一行没有空格就算一个“词”）、字节数。去掉第一行表头，2026 年的数据有 19000 条评论。

Linux 不靠扩展名判断文件类型，`.txt` 改名成 `.png` 内容也不会变。`file` 命令通过读取文件内容来判断类型：

```text
xiaoxu@xinghuo:~/xinghuo$ file code/train.py data/reviews_2025.csv models/model_v1.pkl docs/截图1.png docs /usr/bin/ls
code/train.py:         Unicode text, UTF-8 text
data/reviews_2025.csv: CSV Unicode text, UTF-8 text
models/model_v1.pkl:   data
docs/截图1.png:        PNG image data, 1280 x 720, 8-bit/color RGBA, non-interlaced
docs:                  directory
/usr/bin/ls:           ELF 64-bit LSB pie executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, BuildID[sha1]=44900829b39271d878615772bb2a6ffa422f0891, for GNU/Linux 3.2.0, stripped
```

`text` 是文本文件，可以用 `cat` 看；`data` 表示二进制数据，`ELF` 是可执行程序，这两种**不要用 `cat` 打开**，否则屏幕会显示一堆乱码，甚至把终端搞乱（乱了就输入 `reset` 回车恢复）。

## 3.6 链接文件 { #36 }

### 3.6.1 文件名和 inode { #361 }

要理解链接，先要知道 Linux 怎样保存一个文件。每个文件在硬盘上分成两部分：

- [**inode**](../../appendix/glossary.md#g-inode "索引节点，保存文件的类型、权限、所有者、大小、时间和数据位置等信息，每个文件对应一个，文件名不在其中"){ .term }（索引节点）：保存文件的“档案”，包括大小、所有者、权限、时间、数据存在硬盘的哪些位置等，每个 inode 有一个编号；
- **数据**：文件的实际内容。

而**文件名**并不在 inode 里，它存放在目录中，相当于贴在 inode 上的一张**标签**。`ls -i` 可以显示 inode 编号，`stat` 可以看 inode 里的全部信息<sup class="cite">[[5]](#ref3-5)</sup>：

```text
xiaoxu@xinghuo:~$ stat /etc/hostname
  File: /etc/hostname
  Size: 8               Blocks: 8          IO Block: 4096   regular file
Device: 254,0   Inode: 608305      Links: 1
Access: (0644/-rw-r--r--)  Uid: (    0/    root)   Gid: (    0/    root)
Access: 2026-11-01 10:18:52.675233394 +0800
Modify: 2026-11-01 09:51:31.619993863 +0800
Change: 2026-11-01 10:19:15.507232872 +0800
 Birth: 2026-11-01 09:51:31.619993863 +0800
```

`Inode: 608305` 是编号，`Links: 1` 是**链接数**：有几个文件名指向这个 inode。这就是 `ls -l` 第 2 列的那个数字。

### 3.6.2 硬链接和软链接 { #362 }

`ln` 命令创建链接，有两种：

- [**硬链接**](../../appendix/glossary.md#g-硬链接 "指向同一个 inode 的另一个文件名，与原文件完全平等；删除原文件后仍可访问，不能跨分区、不能链接目录"){ .term }：`ln 原文件 链接名`。给同一个 inode **再贴一张标签**，两个名字完全平等，指向同样的数据，inode 的链接数加 1。
- [**软链接**](../../appendix/glossary.md#g-软链接 "也叫符号链接，一个内容为目标路径的特殊文件，类似快捷方式；原文件删除后失效，可以链接目录"){ .term }（也叫符号链接）：`ln -s 原文件 链接名`。新建一个很小的文件，里面只记着原文件的**名字（路径）**，就像 Windows 的“快捷方式”。

在 `docs` 目录里试一试：

```text
xiaoxu@xinghuo:~/xinghuo/docs$ echo "部署步骤：1. 安装依赖 2. 启动服务" > 部署说明.md
xiaoxu@xinghuo:~/xinghuo/docs$ ln 部署说明.md 硬链接.md
xiaoxu@xinghuo:~/xinghuo/docs$ ln -s 部署说明.md 软链接.md
xiaoxu@xinghuo:~/xinghuo/docs$ ls -li
total 368
877229 -rw-rw-r-- 1 xiaoxu xiaoxu 204800 Oct 12 10:19 截图1.png
877242 -rw-rw-r-- 1 xiaoxu xiaoxu 153600 Oct 22 10:19 截图2.png
877260 -rw-rw-r-- 1 xiaoxu xiaoxu    301 Nov  1 10:19 整理要求.txt
877822 -rw-rw-r-- 2 xiaoxu xiaoxu     47 Nov  1 10:19 硬链接.md
877095 -rw-rw-r-- 1 xiaoxu xiaoxu     55 Oct 29 10:19 笔记.txt
877823 lrwxrwxrwx 1 xiaoxu xiaoxu     15 Nov  1 10:19 软链接.md -> 部署说明.md
877822 -rw-rw-r-- 2 xiaoxu xiaoxu     47 Nov  1 10:19 部署说明.md
```

（第一条命令里的 `>` 把 `echo` 的输出写进文件，第 4 章讲。）仔细看：

- `部署说明.md` 和 `硬链接.md` 的 inode 都是 **877822**，链接数都是 **2**，大小都是 47 字节——它们就是同一个文件的两个名字；
- `软链接.md` 有自己的 inode 877823，类型是 `l`，大小 15 字节（正好是“部署说明.md”这几个字的字节数），后面用 `->` 标出它指向谁。

现在删除原文件，再分别打开两个链接：

```text
xiaoxu@xinghuo:~/xinghuo/docs$ rm 部署说明.md
xiaoxu@xinghuo:~/xinghuo/docs$ ls -li 硬链接.md 软链接.md
877822 -rw-rw-r-- 1 xiaoxu xiaoxu 47 Nov  1 10:19 硬链接.md
877823 lrwxrwxrwx 1 xiaoxu xiaoxu 15 Nov  1 10:19 软链接.md -> 部署说明.md
xiaoxu@xinghuo:~/xinghuo/docs$ cat 硬链接.md
部署步骤：1. 安装依赖 2. 启动服务
xiaoxu@xinghuo:~/xinghuo/docs$ cat 软链接.md
cat: 软链接.md: No such file or directory
```

硬链接照样能打开，链接数从 2 变成了 1；软链接指向的名字没了，它就“断”了（在彩色终端里显示为红色）。原因是：`rm` 删的只是一张**标签**，只有当 inode 的链接数减到 0 时，数据才真正被删除。

下面的动画一步步演示这个过程。

<iframe class="sim-frame" src="../../sims/links/main.html" height="600" loading="lazy" title="硬链接与软链接"></iframe>

动画：硬链接与软链接。按 ①～⑤ 的顺序操作，观察 inode 的链接数和箭头的变化，以及删除原文件后两种链接的不同结果。
{ .sim-caption }

| 比较 | 硬链接 | 软链接 |
|---|---|---|
| 命令 | `ln 原文件 链接名` | `ln -s 原文件 链接名` |
| 本质 | 同一个 inode 的另一个名字 | 一个新文件，内容是原文件的路径 |
| inode 号 | 和原文件相同 | 和原文件不同 |
| 删除原文件后 | 仍然能用 | 失效（断链） |
| 能否链接目录 | 不能 | 能 |
| 能否跨分区 | 不能 | 能 |
| 常见用途 | 较少直接使用 | 很常用：`/bin -> usr/bin`、`python3 -> python3.12`、切换版本 |

!!! warning "考点"
    硬链接与软链接的区别是 HCIA 和期末考试的高频考点：硬链接与原文件 inode 相同、不能跨分区、不能链接目录、删除原文件后仍可用；软链接 inode 不同、可以跨分区和链接目录、删除原文件后失效。`ls -l` 中链接数是第 2 列，软链接类型是 `l`。

### 3.6.3 软链接的常见用途 { #363 }

系统里到处都是软链接：

```text
xiaoxu@xinghuo:~$ ls -l /usr/bin/python3 /etc/localtime
lrwxrwxrwx 1 root root 33 Nov  1 09:50 /etc/localtime -> /usr/share/zoneinfo/Asia/Shanghai
lrwxrwxrwx 1 root root 10 Nov 12  2025 /usr/bin/python3 -> python3.12
```

`python3` 指向 `python3.12`，以后升级到 3.13，只要把链接改指过去，所有写 `python3` 的地方都不用改。`/etc/localtime` 指向上海时区文件，换时区就是换一个链接。方组长说的“切换模型版本”，也可以用同样的办法解决，见实验 3-3。

## 3.7 查找文件 { #37 }

### 3.7.1 `find`：按条件查找 { #371 }

`find` 是最强大的查找命令，格式是：

```text
find  从哪里找  按什么条件找
```

它会从指定目录开始，**逐层**往下找，把符合条件的文件路径列出来。常用条件：

| 条件 | 含义 | 例子 |
|---|---|---|
| `-name "模式"` | 按文件名（可以用通配符，要加引号） | `-name "*.log"` |
| `-iname "模式"` | 按文件名，不区分大小写 | `-iname "readme*"` |
| `-type f` / `-type d` | 只找普通文件 / 只找目录 | `-type d` |
| `-size +1M` | 大于 1 MB（`-1M` 小于，`k`、`M`、`G` 为单位） | `-size +100M` |
| `-mtime -7` | 7 天以内修改过（`+7` 是 7 天以前） | `-mtime -7` |

在整理好的 `xinghuo` 目录里找：

```text
xiaoxu@xinghuo:~/xinghuo$ find . -name "*.log"
./logs/train_1030.log
./logs/train_1029.log
./logs/app.log
xiaoxu@xinghuo:~/xinghuo$ find . -type d
.
./code
./logs
./models
./data
./docs
xiaoxu@xinghuo:~/xinghuo$ find . -size +1M
./models/model_v2.pkl
./models/model_v1.pkl
./data/reviews_2026.csv
./data/reviews_2025.csv
```

多个条件写在一起，表示“同时满足”。找出 7 天内修改过、而且大于 1 MB 的文件，这正是方组长要备份的：

```text
xiaoxu@xinghuo:~/xinghuo$ find . -mtime -7 -size +1M
./models/model_v2.pkl
./data/reviews_2026.csv
```

`find` 列出的顺序是文件在目录里的存储顺序，不一定按字母排序。`-name` 后面的模式**一定要加引号**，否则 bash 会先把 `*.log` 展开，`find` 就收不到通配符了。

在系统目录里查找时，会遇到没有权限的目录：

```text
xiaoxu@xinghuo:~$ find /etc -name passwd
/etc/pam.d/passwd
/etc/passwd
find: ‘/etc/ssl/private’: Permission denied
find: ‘/etc/credstore.encrypted’: Permission denied
find: ‘/etc/credstore’: Permission denied
```

`Permission denied` 表示这几个目录普通用户进不去，不影响其他结果。第 4 章会学到用 `2>/dev/null` 把这些报错“扔进黑洞”。

### 3.7.2 `which`、`whereis`、`locate` { #372 }

找命令和程序，有更简单的工具：

```text
xiaoxu@xinghuo:~$ which python3
/usr/bin/python3
xiaoxu@xinghuo:~$ whereis ls
ls: /usr/bin/ls /usr/share/man/man1/ls.1.gz
```

`which` 在 PATH 里找命令（第 2 章用过）；`whereis` 同时找出命令的程序、源码和 man 手册的位置。

`locate` 查找速度比 `find` 快得多，因为它不是现场去翻硬盘，而是查一个事先建好的文件名数据库。Ubuntu 默认没装，用 `sudo apt install plocate` 安装：

```text
xiaoxu@xinghuo:~$ locate model.pkl
/home/xiaoxu/xinghuo/models/v1/model.pkl
/home/xiaoxu/xinghuo/models/v2/model.pkl
xiaoxu@xinghuo:~$ touch ~/xinghuo/new.txt
xiaoxu@xinghuo:~$ locate new.txt
xiaoxu@xinghuo:~$
```

刚建的 `new.txt` 找不到，因为数据库每天才自动更新一次。想马上找到，先运行 `sudo updatedb` 更新数据库。所以：找系统里早就存在的文件用 `locate`，找刚生成的、或者要按大小时间筛选，用 `find`。

## 3.8 打包与压缩 { #38 }

### 3.8.1 打包和压缩是两件事 { #381 }

- [**打包**](../../appendix/glossary.md#g-打包 "把多个文件和目录合成一个文件，便于传输和备份，大小基本不变"){ .term }：把很多文件和目录合成**一个文件**，方便传输和备份，大小基本不变。Linux 用 `tar` 打包，得到 `.tar` 文件。
- [**压缩**](../../appendix/glossary.md#g-压缩 "用算法减小文件占用的空间，常用 gzip、bzip2、xz 和 zip"){ .term }：用算法把文件变小。常用的有 `gzip`（`.gz`）、`bzip2`（`.bz2`）、`xz`（`.xz`）。

Windows 的 `.zip` 同时做了这两件事。Linux 里最常见的是“先打包再压缩”的 `.tar.gz`（也写作 `.tgz`），`tar` 加一个选项就能一步完成。

### 3.8.2 `tar` 的三个口诀 { #382 }

`tar` 的选项很多，记住三组就够用：

| 要做什么 | 命令 | 口诀 |
|---|---|---|
| 打包并压缩 | `tar -czvf 包名.tar.gz 要打包的文件或目录` | **c**reate 创建 |
| 查看包里有什么 | `tar -tzvf 包名.tar.gz` | lis**t** 列出 |
| 解压 | `tar -xzvf 包名.tar.gz [-C 目标目录]` | e**x**tract 解出 |

其余几个字母：`z` 表示用 gzip 压缩/解压，`v`（verbose）显示处理过程，`f`（file）后面紧跟包的文件名，所以 **`f` 要放在最后**。

```text
xiaoxu@xinghuo:~$ tar -czvf xinghuo-code.tar.gz xinghuo/code
xinghuo/code/
xinghuo/code/predict.py
xinghuo/code/app.py
xinghuo/code/train.py
xinghuo/code/utils.py
xiaoxu@xinghuo:~$ tar -tzvf xinghuo-code.tar.gz
drwxrwxr-x xiaoxu/xiaoxu     0 2026-11-01 10:19 xinghuo/code/
-rw-rw-r-- xiaoxu/xiaoxu    66 2026-11-01 10:19 xinghuo/code/predict.py
-rw-rw-r-- xiaoxu/xiaoxu    58 2026-11-01 10:19 xinghuo/code/app.py
-rw-rw-r-- xiaoxu/xiaoxu    62 2026-11-01 10:19 xinghuo/code/train.py
-rw-rw-r-- xiaoxu/xiaoxu    62 2026-11-01 10:19 xinghuo/code/utils.py
xiaoxu@xinghuo:~$ mkdir -p /tmp/huanyuan
xiaoxu@xinghuo:~$ tar -xzvf xinghuo-code.tar.gz -C /tmp/huanyuan
xinghuo/code/
xinghuo/code/predict.py
xinghuo/code/app.py
xinghuo/code/train.py
xinghuo/code/utils.py
xiaoxu@xinghuo:~$ ls /tmp/huanyuan/xinghuo/code
app.py  predict.py  train.py  utils.py
```

解压时不加 `-C`，就解压到当前目录。注意包里保存的是**相对路径** `xinghuo/code/...`，所以解压到 `/tmp/huanyuan` 后得到的是 `/tmp/huanyuan/xinghuo/code`。

备份文件名里常带上日期，`$(date +%F)` 会被替换成今天的日期（第 10 章讲这种写法）：

```text
xiaoxu@xinghuo:~$ tar -czf backup-$(date +%F).tar.gz xinghuo
xiaoxu@xinghuo:~$ ls -lh backup-*
-rw-rw-r-- 1 xiaoxu xiaoxu 8.5M Nov  1 10:19 backup-2026-11-01.tar.gz
```

把 `z` 换成 `j` 用 bzip2 压缩（`.tar.bz2`），换成 `J` 用 xz 压缩（`.tar.xz`）。拿 `xinghuo/data` 目录（2.6 MB 的评论数据）比较一下：

| 方式 | 命令 | 大小（字节） |
|---|---|---|
| 只打包 | `tar -cf b.tar xinghuo/data` | 2693120 |
| gzip | `tar -czf b.tar.gz xinghuo/data` | 127659 |
| bzip2 | `tar -cjf b.tar.bz2 xinghuo/data` | 72410 |
| xz | `tar -cJf b.tar.xz xinghuo/data` | 20424 |

文本数据重复内容多，压缩效果非常好；xz 压得最小，但最慢。模型文件、图片这类本身就很“随机”的数据，几乎压不小（上面 8.5 MB 的备份里，8 MB 是模型）。

!!! warning "考点"
    `tar` 的选项：`c` 创建、`x` 解包、`t` 查看、`z` gzip、`j` bzip2、`J` xz、`v` 显示过程、`f` 指定文件名、`-C` 指定解压目录。能写出“把某目录打包压缩成 .tar.gz”和“把 .tar.gz 解压到指定目录”的完整命令。

### 3.8.3 `gzip` 和 `zip` { #383 }

`gzip` 只能压缩**单个文件**，压缩后原文件被替换成 `.gz` 文件；`gunzip` 解压：

```text
xiaoxu@xinghuo:~$ gzip /tmp/r.csv
xiaoxu@xinghuo:~$ ls -l /tmp/r.csv*
-rw-rw-r-- 1 xiaoxu xiaoxu 71073 Nov  1 10:19 /tmp/r.csv.gz
xiaoxu@xinghuo:~$ gunzip /tmp/r.csv.gz
xiaoxu@xinghuo:~$ ls -l /tmp/r.csv
-rw-rw-r-- 1 xiaoxu xiaoxu 1500905 Nov  1 10:19 /tmp/r.csv
```

要和 Windows 用户交换文件，用 `zip`/`unzip` 更方便（Ubuntu 可能需要先 `sudo apt install zip unzip`）：

```text
xiaoxu@xinghuo:~$ zip -r docs.zip xinghuo/docs
  adding: xinghuo/docs/ (stored 0%)
  adding: xinghuo/docs/笔记.txt (stored 0%)
  adding: xinghuo/docs/截图2.png (deflated 0%)
  adding: xinghuo/docs/截图1.png (deflated 0%)
  adding: xinghuo/docs/整理要求.txt (deflated 27%)
xiaoxu@xinghuo:~$ unzip -l docs.zip
Archive:  docs.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
        0  2026-11-01 10:19   xinghuo/docs/
       55  2026-10-29 10:19   xinghuo/docs/笔记.txt
   153600  2026-10-22 10:19   xinghuo/docs/截图2.png
   204800  2026-10-12 10:19   xinghuo/docs/截图1.png
      301  2026-11-01 10:19   xinghuo/docs/整理要求.txt
---------                     -------
   358756                     5 files
```

`zip -r` 压缩目录，`unzip -l` 查看内容，`unzip 包名.zip -d 目录` 解压到指定目录。

!!! note "openEuler 怎么做"
    本章所有命令在 openEuler 上用法完全相同。最小安装的 openEuler 可能没有 `tree`、`zip`、`plocate`，用 `sudo dnf install tree zip unzip mlocate` 安装（openEuler 里 locate 由 mlocate 软件包提供）。

!!! cert "证书考点 · HCIA-openEuler · 文件与目录管理"
    目录结构、文件和目录的增删改查、通配符、`find`、硬链接与软链接、`tar` 打包压缩属于“文件系统管理”和“命令行基础”部分。详见[证书考点对照](../../certificate.md)。

## 3.9 本章常见问题对照 { #39 }

| 现象 | 原因 | 解决 |
|---|---|---|
| `mkdir: cannot create directory ‘a/b’: No such file or directory` | 上一级目录不存在 | 加 `-p` |
| `cp: -r not specified; omitting directory` | 复制目录没加 `-r` | `cp -r` |
| `rm: cannot remove 'x': Is a directory` | 删目录没加 `-r` | 确认后用 `rm -r`；空目录用 `rmdir` |
| `rmdir: failed to remove 'x': Directory not empty` | 目录不是空的 | 先看里面有什么，再决定是否 `rm -r` |
| `mv` 之后文件“不见了” | 目标目录名写错，变成了改名 | 用 `ls` 查找，用 `mv` 改回来；移动到目录时目录名后加 `/`，写错会报错 |
| `cat` 一个文件后屏幕满是乱码 | 打开了二进制文件 | 输入 `reset` 回车；先用 `file` 判断类型 |
| `find` 用 `-name *.log` 只找到一部分或报错 | 通配符没加引号，被 bash 提前展开 | 写成 `-name "*.log"` |
| 软链接显示红色，打不开 | 原文件被删除或移动，链接断了 | 重建链接：`ln -sfn 新目标 链接名` |
| `tar: Cowardly refusing to create an empty archive` | 只写了包名，没写要打包的文件 | 在包名后面写上要打包的目录 |
| `gzip: x.csv.gz already exists; do you wish to overwrite (y or n)?` | 同名的 `.gz` 已存在 | 输入 `n` 放弃，先改名旧文件 |

## 3.10 AI 与 Linux：管好模型和数据集 { #310 }

AI 项目最占地方的是模型和数据集：一个 70 亿参数的大语言模型文件有十几 GB，一个图像数据集动辄几十万张图片。管理它们，本章的命令就是主力：

- **看谁占地方**：`du -sh 目录` 显示目录的总大小（disk usage，`-s` 汇总，`-h` 易读）。`du -sh *` 可以比较当前目录下每一项的大小：

    ```text
    xiaoxu@xinghuo:~$ du -sh xinghuo/*
    20K     xinghuo/code
    2.6M    xinghuo/data
    364K    xinghuo/docs
    16K     xinghuo/logs
    8.1M    xinghuo/models
    ```

    在真实项目里，`models` 往往占了九成以上的空间。

- **找出大文件**：`find ~ -size +1G` 找出家目录里超过 1 GB 的文件，清理时先从它们下手。
- **模型和代码分开备份**：代码小、改得勤，可以天天打包备份；模型大、改得少，只在版本更新时备份一次。数据集通常已经压缩过（如图片、`.zip`），再用 `tar -z` 压缩意义不大，用 `tar -cf` 只打包更快。
- **用软链接切换版本**：把 `models/current_model` 做成软链接，程序只认 `current_model`，升级时改链接即可，回退也只要一条命令（实验 3-3）。
- **数据集解压到大硬盘**：很多 AI 服务器的系统盘小、数据盘大（第 8 章讲挂载），用 `tar -xzf 数据集.tar.gz -C /data` 直接解压到数据盘。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 3-1 | ★ 必做 | 20 分钟 | 整理项目目录：建目录、用通配符分类移动文件 |
    | 实验 3-2 | ★ 必做 | 20 分钟 | 查找与打包：找出近期修改的大文件，打包备份并核对 |
    | 实验 3-3 | ☆ 选做 | 15 分钟 | 用软链接切换模型版本 |

    三个实验连着做，都使用 `labs/ch03/make_messy.sh` 生成的文件。运行结果是编者在 Ubuntu 24.04 上实际运行得到的，文件的日期会随你运行脚本的日子变化。

### 实验 3-1 ★ 整理项目目录 { #3-1 }

**实验目的**

1. 会用 `mkdir -p` 和花括号一次建好多级目录；
2. 会用通配符和 `mv` 批量移动文件，用 `cp`、`rm` 完成复制和删除；
3. 养成“先 `ls` 看清楚再动手”的习惯。

**实验环境**：Ubuntu 24.04；或者[网页模拟终端](../../sims/terminal/index.md)的“整理项目（实验 3-1）”场景（文件相同，但文件很小）。

**实验数据**：随书源码 `labs/ch03/make_messy.sh`。

**实验步骤**

第一档 · 跑通：

1. **生成乱放的文件。** 把 `make_messy.sh` 放到家目录（方法同实验 2-1），运行：

    ```text
    xiaoxu@xinghuo:~$ bash make_messy.sh
    已生成 15 个文件和 整理要求.txt，运行 ls -l 看看
    xiaoxu@xinghuo:~$ cat 整理要求.txt
    在家目录下建 xinghuo 目录，里面建 code data models logs docs 五个子目录：
      .py 文件 → code    .csv 和 stopwords.txt → data
      .pkl → models      .log → logs        其余 → docs
    提示：mkdir -p xinghuo/{code,data,models,logs,docs} 一次建好；mv *.py xinghuo/code/
    ```

2. **建目录。** 用一条命令建好 `xinghuo` 和它的 5 个子目录，用 `ls -F xinghuo` 检查。
3. **分类移动。** 每类文件**先用 `ls` 确认**匹配到了哪些，再 `mv`。例如：

    ```bash
    ls *.py
    mv *.py xinghuo/code/
    ```

    依次处理 `.csv` 和 `stopwords.txt`、`.pkl`、`.log`，剩下的移到 `docs`。
4. **检查结果。** 运行 `ls`，家目录里应该只剩 `make_messy.sh`、`xinghuo`（以及之前实验留下的 `xunbao`）；运行 `tree xinghuo`（没有 `tree` 就用 `ls -R xinghuo`），结果应和 3.4 节一致：6 个目录、16 个文件。

第二档 · 改一改：

1. 把 `code/train.py` 复制一份叫 `train_bak.py`，再把它改名为 `train_old.py`，最后用 `rm -i` 删除它。
2. 把整个 `code` 目录复制成 `code_bak`，先试一下不加 `-r` 的报错，再加 `-r` 完成，最后删掉 `code_bak`。
3. 在 `docs` 里新建空文件 `部署说明.md`，用 `ls -l` 看它的大小和时间。

第三档 · 挑战（选做）：用一条 `ls` 命令只列出 `logs` 目录中 10 月 29 日和 10 月 30 日的两个训练日志（提示：`?` 或 `[ ]`）；再想想 `rm xinghuo/*/*.log` 会删掉哪些文件（**只想不做**，用 `ls xinghuo/*/*.log` 验证）。

**实验记录表**

| 项目 | 你的命令 | 结果 |
|---|---|---|
| 一次建好 6 个目录 | | |
| 移动 `.csv` 和 `stopwords.txt` | | |
| `tree xinghuo` 最后一行 | — | |
| 复制目录不加 `-r` 的报错 | | |
| 删除 `train_old.py` 时的提示 | | |
| 挑战：只列出两个训练日志 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `mv: target 'xinghuo/code/': No such file or directory` | 目录还没建，或名字拼错 | 先 `ls -F xinghuo` 检查 |
| `mv: cannot stat '*.csv': No such file or directory` | 当前目录下已经没有 `.csv` 文件了（已经移过或不在家目录） | 用 `pwd`、`ls` 确认位置 |
| 文件被移成了一个叫 `code` 的文件 | 只移动一个文件、目标又没写 `/` 且目录不存在时，`mv` 会把文件改名为 `code` | 用 `file code` 确认，改回原名，建好目录再移动；目标目录后面加 `/` 可以避免 |
| 中文文件名不好输入 | — | 输入前一两个字后按 Tab 补全，或用通配符 `截图?.png` |

**思考与练习**

1. 第 3 步为什么要“先 `ls` 再 `mv`”？如果是 `rm`，这个习惯为什么更重要？
2. 为什么 `mkdir -p` 比 `mkdir` 更适合写在脚本里？

**实验报告要求**：提交实验记录表，附 `tree xinghuo` 的截图。

### 实验 3-2 ★ 查找与打包 { #3-2 }

**实验目的**

1. 会用 `find` 按名字、类型、大小、时间组合查找文件；
2. 会用 `tar` 打包压缩、查看、解压，并核对备份是否完整；
3. 会用 `du -sh` 查看目录大小。

**实验环境**：Ubuntu 24.04，已完成实验 3-1。

**实验数据**：实验 3-1 整理好的 `~/xinghuo`。

**实验步骤**

第一档 · 跑通：

1. **按条件查找。** 进入 `~/xinghuo`，依次运行下面的命令，把结果数量填入记录表：

    ```bash
    cd ~/xinghuo
    find . -name "*.log"
    find . -type d
    find . -size +1M
    find . -mtime -7 -type f
    find . -mtime -7 -size +1M
    ```

    最后一条应该找出 `model_v2.pkl` 和 `reviews_2026.csv` 两个文件。

2. **打包备份。** 回到家目录，把整个项目打包成带日期的压缩包：

    ```bash
    cd ~
    tar -czvf backup-$(date +%F).tar.gz xinghuo
    ls -lh backup-*
    ```

3. **核对备份。** 查看包里的文件数量，再解压到 `/tmp` 下的新目录，和原目录比较：

    ```bash
    tar -tzf backup-*.tar.gz | wc -l
    mkdir -p /tmp/check
    tar -xzf backup-*.tar.gz -C /tmp/check
    du -sh xinghuo /tmp/check/xinghuo
    ```

    两个目录的大小应该相同。

**运行结果**（第 2 步）

```text
xiaoxu@xinghuo:~$ ls -lh backup-*
-rw-rw-r-- 1 xiaoxu xiaoxu 8.5M Nov  1 10:19 backup-2026-11-01.tar.gz
```

第二档 · 改一改：

1. 用 `find` 找出 `xinghuo` 中所有大于 100 KB 的 `.png` 文件（提示：`-name` 和 `-size +100k` 同时用）。
2. 只把**最近 7 天修改过的大于 1 MB 的文件**打包成 `recent.tar.gz`。提示：`tar` 后面可以直接写多个文件，把第 1 步找到的两个文件路径写上去。
3. 用 `j` 和 `J` 分别把 `xinghuo/data` 打包压缩，比较三种压缩包的大小，填入记录表。

第三档 · 挑战（选做）：`find` 有一个 `-exec` 选项，可以对找到的每个文件执行一条命令。试试 `find . -name "*.log" -exec ls -l {} \;`，说说 `{}` 和 `\;` 分别代表什么（提示：`man find` 里搜索 `-exec`）。

**实验记录表**

| 项目 | 命令 | 结果 |
|---|---|---|
| `.log` 文件个数 | | |
| 目录个数（含 `.`） | | |
| 大于 1 MB 的文件 | | |
| 7 天内修改且大于 1 MB 的文件 | | |
| 备份包的文件名和大小 | | |
| 包里的条目数（`tar -tzf … \| wc -l`，编者的结果是 22，在 docs 里建过“部署说明.md”的是 23） | | |
| `.tar.gz`、`.tar.bz2`、`.tar.xz` 的大小 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| ``find: paths must precede expression: `y.log'`` | `-name` 后面的通配符没加引号，被 bash 展开成了多个文件名 | 写成 `-name "*.log"` |
| `-mtime -7` 什么也没找到 | `make_messy.sh` 是很多天前运行的，文件时间已经超过 7 天 | 重新运行 `make_messy.sh` 再做实验 3-1，或把 `-7` 改大 |
| ``tar: Removing leading `/' from member names`` | 打包时用了绝对路径，tar 自动去掉开头的 `/` | 这是提示不是错误，解压时会得到相对路径 |
| `tar (child): xxx.tar.gz: Cannot open: No such file or directory` | 解压时包名写错 | 用 Tab 补全包名 |

**思考与练习**

1. 为什么备份文件名里要带日期？如果每天都备份，一个月后会有什么问题？（第 7 章会用定时任务自动清理旧备份。）
2. 为什么 `backup` 包是 8.5 MB，而 `xinghuo/data` 打包后只有 0.1 MB 左右？

**实验报告要求**：提交记录表，附 `tar -tzvf` 查看备份内容的截图。

### 实验 3-3 ☆ 用软链接切换模型版本 { #3-3 }

**实验目的**

1. 会用 `ln -s` 创建软链接，用 `ls -l`、`readlink` 查看链接指向；
2. 会用 `ln -sfn` 安全地修改软链接；
3. 体会“改一个链接就切换版本”的运维方法。

**实验环境**：Ubuntu 24.04，已完成实验 3-1。

**实验数据**：`~/xinghuo/models` 中的两个模型文件。

**实验步骤**

第一档 · 跑通：

1. **按版本整理模型。** 每个版本一个目录，模型统一叫 `model.pkl`，再写一个说明文件：

    ```bash
    cd ~/xinghuo/models
    mkdir v1 v2
    mv model_v1.pkl v1/model.pkl
    mv model_v2.pkl v2/model.pkl
    echo "版本 v1，准确率 0.86" > v1/说明.txt
    echo "版本 v2，准确率 0.91" > v2/说明.txt
    ```

2. **创建软链接指向 v1**，程序以后只读 `current_model/model.pkl`：

    ```text
    xiaoxu@xinghuo:~/xinghuo/models$ ln -s v1 current_model
    xiaoxu@xinghuo:~/xinghuo/models$ ls -l
    total 8
    lrwxrwxrwx 1 xiaoxu xiaoxu    2 Nov  1 10:19 current_model -> v1
    drwxrwxr-x 2 xiaoxu xiaoxu 4096 Nov  1 10:19 v1
    drwxrwxr-x 2 xiaoxu xiaoxu 4096 Nov  1 10:19 v2
    xiaoxu@xinghuo:~/xinghuo/models$ cat current_model/说明.txt
    版本 v1，准确率 0.86
    ```

3. **切换到 v2。** 用 `ln -sfn` 修改链接（`-f` 强制覆盖已有的链接，`-n` 把已有的链接当作普通文件，而不是进入它指向的目录）：

    ```text
    xiaoxu@xinghuo:~/xinghuo/models$ ln -sfn v2 current_model
    xiaoxu@xinghuo:~/xinghuo/models$ ls -l current_model
    lrwxrwxrwx 1 xiaoxu xiaoxu 2 Nov  1 10:19 current_model -> v2
    xiaoxu@xinghuo:~/xinghuo/models$ cat current_model/说明.txt
    版本 v2，准确率 0.91
    xiaoxu@xinghuo:~/xinghuo/models$ readlink -f current_model
    /home/xiaoxu/xinghuo/models/v2
    ```

    `readlink -f` 显示链接最终指向的绝对路径。

第二档 · 改一改：

1. 回退到 v1，只用一条命令。
2. **故意犯一次错**：在 `current_model` 指向 v1 时，运行**不带 `-n`** 的 `ln -sf v2 current_model`，然后运行 `ls -l v1` 和 `readlink current_model`，看看发生了什么。编者的结果：

    ```text
    xiaoxu@xinghuo:~/xinghuo/models$ ls -l v1
    total 3076
    -rw-rw-r-- 1 xiaoxu xiaoxu 3145728 Oct 17 10:19 model.pkl
    lrwxrwxrwx 1 xiaoxu xiaoxu       2 Nov  1 10:19 v2 -> v2
    -rw-rw-r-- 1 xiaoxu xiaoxu      27 Nov  1 10:19 说明.txt
    xiaoxu@xinghuo:~/xinghuo/models$ readlink current_model
    v1
    ```

    `current_model` 没变，反而在 `v1` 里面多了一个指向自己的坏链接 `v2 -> v2`。原因是 `current_model` 指向一个目录，不加 `-n` 时，`ln` 把它当成目录，把新链接建到了目录里面。用 `rm v1/v2` 删掉这个坏链接。

第三档 · 挑战（选做）：在 `~/xinghuo/code` 下写一个 `config.txt`，内容是 `MODEL_PATH=/home/xiaoxu/xinghuo/models/current_model/model.pkl`。想一想：切换模型版本时，这个配置文件需要改吗？如果不用软链接，每次升级要改几处？

**实验记录表**

| 项目 | 你的命令 | 结果 |
|---|---|---|
| 创建指向 v1 的软链接 | | |
| `ls -l` 中链接一行的第一个字符 | — | |
| 切换到 v2 | | |
| 回退到 v1 | | |
| 不加 `-n` 时发生了什么 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| 再运行一次 `ln -s v2 current_model`，链接没变 | `current_model` 已经指向目录，新链接被建到了 `v1` 里面（和第二档第 2 题一样） | 删掉 `v1/v2`，改用 `ln -sfn` |
| 链接显示红色、`cat` 报 `No such file or directory` | 链接目标写错，比如写成了 `V1` | `ls -l` 看指向，用 `ln -sfn` 改正 |
| 用绝对路径建的链接，移动整个项目后断了 | 绝对路径的软链接移动后仍指向旧位置 | 同一个目录内的版本切换用相对路径（`v1`） |

**思考与练习**

1. 这里为什么用软链接而不用硬链接？（提示：硬链接能不能链接目录？）
2. 系统里的 `/usr/bin/python3 -> python3.12` 和本实验的做法有什么相同之处？

**实验报告要求**：提交记录表，附切换到 v2 后 `ls -l` 和 `cat current_model/说明.txt` 的截图。

## 本章小结

- Linux 的目录结构遵循 **FHS**：`/etc` 配置、`/home` 家目录、`/root` 管理员家目录、`/var` 日志等变化数据、`/tmp` 临时、`/usr` 系统软件、`/opt` 第三方软件、`/boot` 启动、`/dev` 设备、`/proc` 内核信息。**一切皆文件**：设备和系统状态也表现为文件。
- 新建：`mkdir -p` 建多级目录（配合花括号一次建多个），`touch` 建空文件或改时间。删除：`rmdir` 删空目录，`rm` 删文件，`rm -r` 删目录；`rm` 不进回收站，删除前先 `ls`，不确定用 `-i`。
- 复制和移动：`cp 源 目标`，目录加 `-r`；`mv` 既能移动又能改名；`-i` 覆盖前确认。
- **通配符**：`*` 任意多个字符，`?` 一个字符，`[ ]` 其中一个字符；由 bash 先展开再交给命令。
- 查看：`cat` 看短文件，`less` 分页，`head`/`tail -n` 看头尾（`tail -f` 盯日志），`wc -l` 数行，`file` 判断类型。
- **inode** 保存文件的属性和数据位置，文件名是贴在 inode 上的标签。**硬链接**是同一个 inode 的另一个名字，删除原文件仍可用；**软链接**是记着路径的新文件，原文件删除后失效，可以链接目录、跨分区。
- 查找：`find 位置 条件`（`-name`、`-type`、`-size`、`-mtime`，可组合），`which`/`whereis` 找命令，`locate` 查数据库（`updatedb` 更新）。
- **打包**与**压缩**：`tar -czvf` 打包压缩、`tar -tzvf` 查看、`tar -xzvf … -C 目录` 解压；`j`/`J` 换用 bzip2/xz；`gzip`/`gunzip` 压缩单个文件；`zip -r`/`unzip` 与 Windows 交换文件；`du -sh` 看目录大小。

```mermaid
mindmap
  root((第 3 章<br/>文件与目录管理))
    目录结构
      FHS
      etc var home tmp usr opt
      一切皆文件 dev proc
    新建与删除
      mkdir -p 花括号
      touch
      rmdir rm -r -i
      rm 不进回收站
    复制与移动
      cp -r -i
      mv 移动和改名
    通配符
      星号 问号 方括号
      bash 先展开
    查看文件
      cat less
      head tail -f
      wc file
    链接
      inode
      硬链接 ln
      软链接 ln -s
      切换版本 ln -sfn
    查找
      find name type size mtime
      which whereis locate
    打包压缩
      tar czvf tzvf xzvf
      gzip zip
      du -sh
```

**下一章预告**

文件整理好了，可是情感分析应用又报错了，日志有一万多行。下一章学习**文本处理**：用 `nano` 和 `vim` 编辑配置文件，用重定向把命令的结果存进文件，用管道 `|` 把多个命令像流水线一样接起来，用 `grep` 从日志里找出所有报错，统计出哪个 IP 访问最多——这些都是运维人员每天必用的本领。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref3-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref3-2"></span>[2] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第 4 章“操作文件与目录”讲通配符、`cp`、`mv`、`rm`、`ln`，第 17 章讲 `find`，第 18 章讲归档与压缩，与本章对应。</span>
- <span id="ref3-3"></span>[3] 鸟哥. 鸟哥的 Linux 私房菜：基础学习篇[M]. 4 版. 北京: 人民邮电出版社, 2018.
    <span class="ref-note">第 5～8 章讲目录配置、文件与目录管理、inode 与链接、压缩打包，讲得更深入，可作扩展阅读。</span>

**标准与官方文档**

- <span id="ref3-1"></span>[1] The Linux Foundation. Filesystem Hierarchy Standard, Version 3.0[S/OL]. (2015-06-03)[2026-11-01]. <https://refspecs.linuxfoundation.org/FHS_3.0/fhs/index.html>.
    <span class="ref-note">文件系统层次标准原文，第 3 章逐个规定根目录下各目录的用途，对应 3.1 节。</span>
- <span id="ref3-4"></span>[4] Free Software Foundation. GNU tar Manual[EB/OL]. [2026-11-01]. <https://www.gnu.org/software/tar/manual/>.
    <span class="ref-note">tar 的官方手册，三种操作模式（创建、列出、解出）和压缩选项的权威说明，对应 3.8 节。</span>
- <span id="ref3-5"></span>[5] KERRISK M. inode(7) — Linux manual page[EB/OL]. [2026-11-01]. <https://man7.org/linux/man-pages/man7/inode.7.html>.
    <span class="ref-note">inode 中保存的信息（类型、权限、链接数、大小、时间等）的说明，对应 3.6.1 节。</span>
- <span id="ref3-6"></span>[6] Free Software Foundation. GNU Findutils Manual: Finding Files[EB/OL]. [2026-11-01]. <https://www.gnu.org/software/findutils/manual/html_mono/find.html>.
    <span class="ref-note">find、locate、updatedb 的官方手册，`-size`、`-mtime` 的取整规则在这里有详细说明，对应 3.7 节。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="B" markdown>

**1.** Linux 系统中，存放系统和软件配置文件的目录是（　　）。

- A. `/var`
- B. `/etc`
- C. `/usr`
- D. `/opt`

</div>

??? tip "答案与解析"
    **答案：B**

    `/etc` 存放配置文件；`/var` 存放日志等变化的数据，`/usr` 存放系统软件，`/opt` 存放第三方软件。

    考查：FHS 目录用途 · 认知层次：记忆 · [回看 3.1.1](#311)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**2.** 要一次建好多级目录 `a/b/c`（`a` 还不存在），应使用（　　）。

- A. `mkdir a/b/c`
- B. `mkdir -r a/b/c`
- C. `touch a/b/c`
- D. `mkdir -p a/b/c`

</div>

??? tip "答案与解析"
    **答案：D**

    `-p` 会把路径上缺少的上级目录一并建好。不加 `-p` 会报 `No such file or directory`；`mkdir` 没有 `-r` 选项；`touch` 建的是文件。

    考查：mkdir -p · 认知层次：应用 · [回看 3.2.1](#321)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**3.** 运行 `cp code docs/` 显示 `cp: -r not specified; omitting directory 'code'`，原因是（　　）。

- A. `docs` 目录不存在
- B. 没有权限
- C. 复制目录需要加 `-r` 选项
- D. `code` 是一个文件

</div>

??? tip "答案与解析"
    **答案：C**

    报错的意思是“没有指定 -r，跳过目录 code”。复制目录要用 `cp -r`。

    考查：cp -r · 认知层次：应用 · [回看 3.3.1](#331)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**4.** 在 Linux 中给文件 `a.txt` 改名为 `b.txt`，应使用（　　）。

- A. `mv a.txt b.txt`
- B. `rename a.txt`
- C. `cp a.txt b.txt`
- D. `cd a.txt b.txt`

</div>

??? tip "答案与解析"
    **答案：A**

    Linux 用 `mv` 改名。`cp` 会保留原文件，得到两个文件。

    考查：mv 改名 · 认知层次：记忆 · [回看 3.3.2](#332)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**5.** 当前目录下有 `train_1029.log`、`train_1030.log`、`app.log`、`train_1.log`，`ls train_10??.log` 会列出（　　）。

- A. 全部 4 个文件
- B. `train_1029.log` 和 `train_1030.log`
- C. 只有 `train_1.log`
- D. `train_1029.log`、`train_1030.log` 和 `train_1.log`

</div>

??? tip "答案与解析"
    **答案：B**

    `?` 恰好匹配一个字符，`10??` 要求 `10` 后面正好两个字符，只有 `1029` 和 `1030` 符合。

    考查：通配符 · 认知层次：应用 · [回看 3.4](#34)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**6.** 只查看日志文件 `app.log` 的最后 20 行，正确的命令是（　　）。

- A. `head -n 20 app.log`
- B. `cat -20 app.log`
- C. `tail -n 20 app.log`
- D. `less -20 app.log`

</div>

??? tip "答案与解析"
    **答案：C**

    `tail` 显示末尾，`head` 显示开头，`-n 20` 指定行数。

    考查：head 与 tail · 认知层次：应用 · [回看 3.5.1](#351)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**7.** 关于软链接，下列说法正确的是（　　）。

- A. 软链接和原文件的 inode 号相同
- B. 删除原文件后软链接仍能正常打开
- C. 软链接不能指向目录
- D. 软链接用 `ln -s` 创建，`ls -l` 中类型显示为 `l`

</div>

??? tip "答案与解析"
    **答案：D**

    软链接是一个新文件，inode 号不同，里面存的是原文件的路径；原文件删除后失效；可以指向目录。A、B 描述的是硬链接的特点。

    考查：软链接 · 认知层次：理解 · [回看 3.6.2](#362)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**8.** 要在当前目录下查找所有扩展名为 `.log` 的文件，正确的命令是（　　）。

- A. `find . -name "*.log"`
- B. `find *.log`
- C. `find . -type "*.log"`
- D. `locate . -name "*.log"`

</div>

??? tip "答案与解析"
    **答案：A**

    `find` 的格式是“find 位置 条件”，按名字用 `-name`，模式要加引号。`-type` 是按文件类型（`f`、`d`）。

    考查：find -name · 认知层次：应用 · [回看 3.7.1](#371)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**9.** 把 `backup.tar.gz` 解压到 `/tmp/restore` 目录，正确的命令是（　　）。

- A. `tar -czvf backup.tar.gz /tmp/restore`
- B. `tar -xzvf backup.tar.gz -C /tmp/restore`
- C. `tar -tzvf backup.tar.gz /tmp/restore`
- D. `gunzip backup.tar.gz /tmp/restore`

</div>

??? tip "答案与解析"
    **答案：B**

    `x` 解包，`z` gzip，`v` 显示过程，`f` 指定包名，`-C` 指定解压目录。A 是创建（会把 `/tmp/restore` 打包进去，覆盖原来的包），C 是查看。

    考查：tar 解压 · 认知层次：应用 · [回看 3.8.2](#382)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** 下列关于硬链接的说法，正确的有（　　）。

- A. 硬链接与原文件的 inode 号相同
- B. 创建硬链接后，`ls -l` 第 2 列的链接数会加 1
- C. 硬链接可以跨分区创建
- D. 删除原文件后，硬链接仍可以访问文件内容

</div>

??? tip "答案与解析"
    **答案：ABD**

    硬链接是同一个 inode 的另一个名字，只能在同一个分区（文件系统）内创建，也不能链接目录。

    考查：硬链接 · 认知层次：理解 · [回看 3.6.2](#362)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**11.** 下列命令中，在使用前应当特别小心、最好先用 `ls` 确认对象的有（　　）。

- A. `rm *.log`
- B. `ls -la`
- C. `rm -rf build/`
- D. `mv *.csv data/`

</div>

??? tip "答案与解析"
    **答案：ACD**

    `rm` 删除不可恢复，`mv` 写错目标可能把文件改名或覆盖。`ls -la` 只是查看，不会改动任何东西。

    考查：安全使用 rm 和 mv · 认知层次：评价 · [回看 3.2.3](#323)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BC" markdown>

**12.** 下列目录中，内容由内核在内存中实时生成、不占硬盘空间的有（　　）。

- A. `/etc`
- B. `/proc`
- C. `/sys`
- D. `/var/log`

</div>

??? tip "答案与解析"
    **答案：BC**

    `/proc` 和 `/sys` 是虚拟文件系统，读取时由内核实时生成。`/etc` 和 `/var/log` 都是硬盘上的普通目录。

    考查：一切皆文件 · 认知层次：理解 · [回看 3.1.2](#312)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABC" markdown>

**13.** `tar` 命令中，下列选项字母与含义对应正确的有（　　）。

- A. `c`：创建包
- B. `x`：解开包
- C. `z`：使用 gzip 压缩或解压
- D. `v`：指定包的文件名

</div>

??? tip "答案与解析"
    **答案：ABC**

    `v` 是显示处理过程（verbose），指定包名的是 `f`。

    考查：tar 的选项 · 认知层次：记忆 · [回看 3.8.2](#382)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** 在 Linux 命令行用 `rm` 删除的文件会先放进回收站，可以随时恢复。

</div>

??? tip "答案与解析"
    **答案：×**

    命令行的 `rm` 直接删除，不经过回收站，基本无法恢复。

    考查：rm 的风险 · 认知层次：记忆 · [回看 3.2.3](#323)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** `rmdir` 只能删除空目录。

</div>

??? tip "答案与解析"
    **答案：√**

    目录不为空时 `rmdir` 报 `Directory not empty`，要删除非空目录用 `rm -r`。

    考查：rmdir · 认知层次：记忆 · [回看 3.2.3](#323)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** Linux 根据文件的扩展名判断文件类型，把 `a.txt` 改名为 `a.png` 后它就成了图片。

</div>

??? tip "答案与解析"
    **答案：×**

    Linux 不依赖扩展名，改名不会改变文件内容。`file` 命令通过读取内容判断类型。

    考查：file 命令 · 认知层次：理解 · [回看 3.5.3](#353)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** 刚新建的文件用 `locate` 可能找不到，需要先运行 `sudo updatedb` 更新数据库。

</div>

??? tip "答案与解析"
    **答案：√**

    `locate` 查的是事先建好的文件名数据库，数据库默认每天更新一次。

    考查：locate · 认知层次：理解 · [回看 3.7.2](#372)
    { .quiz-meta }

**四、简答题**

**18.** 用“标签和档案”的比喻，说明为什么删除原文件后硬链接仍能打开，而软链接不能。

??? tip "答案与解析"
    **参考答案：** 文件的内容和属性保存在 inode（档案）里，文件名只是贴在档案上的标签。硬链接是在同一份档案上再贴一张标签，删除原文件只是撕掉了其中一张标签，档案上还有另一张，链接数不为 0，内容就还在，所以硬链接能打开。软链接是一张单独的便条，上面写着“去找名叫某某的标签”，原文件名被撕掉后，按便条就找不到了，所以软链接失效。

    考查：inode 与链接 · 认知层次：理解 · [回看 3.6](#36)
    { .quiz-meta }

**19.** 方组长要求每天备份星火小组的代码目录 `~/xinghuo/code`，备份文件名中要包含日期，并放到 `/tmp/backup` 目录。写出完成这项工作的命令，并说明怎样确认备份是完整的。

??? tip "答案与解析"
    **参考答案：** `mkdir -p /tmp/backup`，然后 `tar -czvf /tmp/backup/code-$(date +%F).tar.gz -C ~/xinghuo code`（或在 `~/xinghuo` 下运行 `tar -czvf /tmp/backup/code-$(date +%F).tar.gz code`）。确认方法：用 `tar -tzvf` 查看包内文件列表，与 `ls -R` 的结果比对；或者解压到另一个目录，用 `du -sh` 比较大小、用 `diff -r` 比较内容。

    考查：tar 打包与核对 · 认知层次：应用 · [回看实验 3-2](#3-2)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成并写出命令：① 在家目录下建 `lianxi/{a,b,c}` 三个目录；② 在 `lianxi/a` 中新建空文件 `1.txt`、`2.txt`、`3.log`；③ 用通配符把所有 `.txt` 文件复制到 `lianxi/b`；④ 在 `lianxi/c` 中建一个指向 `../a/3.log` 的软链接 `latest.log`；⑤ 把整个 `lianxi` 打包压缩为 `lianxi.tar.gz`，并查看包内容。

??? tip "答案与解析"
    **参考做法：** ① `mkdir -p ~/lianxi/{a,b,c}`；② `cd ~/lianxi/a && touch 1.txt 2.txt 3.log`；③ `cp ~/lianxi/a/*.txt ~/lianxi/b/`；④ `cd ~/lianxi/c && ln -s ../a/3.log latest.log`，用 `ls -l` 确认显示 `latest.log -> ../a/3.log`；⑤ `cd ~ && tar -czvf lianxi.tar.gz lianxi`，`tar -tzvf lianxi.tar.gz` 查看。

    考查：文件管理综合操作 · 认知层次：应用 · [回看 3.2](#32)
    { .quiz-meta }
