---
title: 第 6 章 软件安装与包管理
description: 理解软件包、依赖和软件源，会换国内镜像源，用 apt 安装、查询、卸载软件，了解 openEuler 的 rpm 和 dnf；为 AI 应用建 Python 虚拟环境并运行起来，装好 Nginx，初步认识容器和 iSula
---

# 第 6 章 软件安装与包管理

!!! abstract "本章学时"
    理论 4 学时（线上 3 + 线下 1）· 本章 3 个实验安排在课后完成（★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **说出** Linux 上安装软件的几种方式，**解释**软件包、依赖、软件源的含义（理解）；
2. **会改** Ubuntu 的软件源为国内镜像，改错时能恢复（应用）；
3. **会用** `apt update`、`upgrade`、`search`、`show`、`install`、`remove`、`autoremove` 和 `dpkg -l`、`-L`、`-S` 管理和查询软件（应用）；
4. **说出** openEuler 上 `rpm`、`dnf` 与 Ubuntu 上 `dpkg`、`apt` 的对应关系（理解）；
5. **会用** `venv` 为项目建 Python 虚拟环境，用 pip 和 `requirements.txt` 安装依赖，**解释**为什么不要用 `sudo pip`（应用、评价）；
6. **说出**容器和软件包的区别，**知道** iSula 的基本命令（了解）。

!!! info "先修要求"
    学完第 2～5 章，会用 `sudo`、`vim`、`cat`、`ls -l`。本章要从网上下载软件，请确认你的 Ubuntu 能上网（运行 `ping -c 3 www.baidu.com` 能看到回应）。本章只讲怎样**安装和运行** Python 程序，不讲 Python 语法（语法见《Python 编程》课）。

??? abstract "本章概念清单（8 个，点击查看定义和例子）"
    1. [软件包](../../appendix/glossary.md#g-软件包)
    2. [依赖](../../appendix/glossary.md#g-依赖)
    3. [软件源](../../appendix/glossary.md#g-软件源)
    4. [镜像站](../../appendix/glossary.md#g-镜像站)
    5. [APT](../../appendix/glossary.md#g-APT)
    6. [DNF](../../appendix/glossary.md#g-DNF)
    7. [虚拟环境](../../appendix/glossary.md#g-虚拟环境)
    8. [容器](../../appendix/glossary.md#g-容器)

## 情景导入

账号开好了，方组长把小组的“评论情感分析”小应用交给小许：“这是小周写的，输入一句商品评论，判断是好评还是差评。它要 Python 3.12，还要装 Flask 等几个库，前面再放一个 Nginx 网页服务器。你把它在服务器上跑起来。”

在 Windows 上装软件，小许习惯了上网搜索、下载安装包、一路点“下一步”。可服务器没有图形界面，到哪里去下载？下载的东西安全吗？装 A 软件提示缺 B，装 B 又提示缺 C，怎么办？

老马说：“Linux 早就解决了这些问题。它有一个官方的‘应用商店’，叫**软件源**，一条命令就能把软件连同它需要的所有零件一起装好。你要学的是用好这个应用商店，再给 Python 程序建一个独立的‘小房间’，免得把系统弄乱。”

这一章，小许要学会装卸软件、换国内镜像加速下载，为情感分析应用准备好 Python 环境，并把 Nginx 装好，让浏览器能访问服务器。

## 6.1 Linux 上怎样装软件 { #61 }

### 6.1.1 几种安装方式 { #611 }

| 方式 | 怎样做 | 优点 | 缺点 | 本书建议 |
|---|---|---|---|---|
| **包管理器** | `sudo apt install 软件名` | 一条命令装好，自动处理依赖，能统一升级和卸载，来源可信 | 版本可能不是最新 | **首选** |
| 源码编译 | 下载源代码，`./configure`、`make`、`make install` | 能装最新版、能自定义 | 步骤多，要装编译器，出错难查，卸载麻烦 | 了解（6.7 节） |
| 官方二进制包或安装脚本 | 从软件官网下载压缩包解压，或运行官方脚本 | 能装到官方最新版 | 不受包管理器管理，要自己升级 | 只用于官方明确推荐的软件 |
| Snap、AppImage、容器 | `snap install`、运行容器镜像等 | 自带所有依赖，不影响系统 | 体积大；部分在 WSL 中不能用 | 了解（6.7、6.8 节） |

服务器上装软件，**能用包管理器就用包管理器**。

### 6.1.2 软件包和依赖 { #612 }

[**软件包**](../../appendix/glossary.md#g-软件包 "把程序文件、配置文件、说明文档和安装信息打包成的一个文件，Ubuntu 用 .deb，openEuler 用 .rpm"){ .term }就是把一个软件的程序文件、配置文件、说明文档，再加上“装到哪里、需要什么”这些信息，打包成的一个文件。两大家族的格式不同：

| 家族 | 代表发行版 | 包格式 | 底层工具 | 上层工具（自动处理依赖） |
|---|---|---|---|---|
| Debian 系 | Debian、Ubuntu、统信 UOS、银河麒麟桌面版 | `.deb` | `dpkg` | `apt` |
| Red Hat 系 | RHEL、CentOS、openEuler、Fedora | `.rpm` | `rpm` | `dnf`（旧名 `yum`） |

一个软件往往要用到别的软件提供的功能，这叫[**依赖**](../../appendix/glossary.md#g-依赖 "一个软件包运行时需要的其他软件包；包管理器安装时会自动把缺的依赖一起装上"){ .term }。比如进程查看器 htop 要用到 libnl 这个网络库，装 htop 之前必须先有 libnl。这些“零件”大多是**共享库**（文件名以 `lib` 开头），很多程序共用一份，不用每个程序各带一份，既省空间，修补一个安全漏洞也只要更新一个包。

手动装软件时，最怕“装 A 缺 B，装 B 缺 C”，这叫**依赖地狱**。包管理器的价值就在于：它知道每个包依赖什么，会把缺的依赖一次性全部装上；卸载时也能告诉你哪些依赖已经没人用了。

### 6.1.3 软件源：Linux 的应用商店 { #613 }

[**软件源**](../../appendix/glossary.md#g-软件源 "存放大量软件包和索引的服务器，包管理器从这里查找和下载软件，也叫软件仓库"){ .term }（也叫**软件仓库**，repository）是存放成千上万个软件包的服务器，就像手机上的应用商店：

| 应用商店 | 软件源 |
|---|---|
| 商店里有哪些 App 的目录 | 软件包**索引**（包名、版本、依赖、校验值） |
| 打开商店时刷新一下 | `sudo apt update` 下载最新的索引 |
| 点“安装” | `sudo apt install 包名` |
| 商店审核过的 App 才能上架 | 软件包都有发行版的**数字签名**，被篡改过的包 apt 拒绝安装 |

Ubuntu 官方的软件源服务器在国外，从国内下载可能很慢。好在国内很多大学和公司把官方软件源完整地复制了一份，叫[**镜像站**](../../appendix/glossary.md#g-镜像站 "完整复制官方软件源并定期同步的服务器，国内常用清华、中科大、阿里云等，用来加快下载"){ .term }，比如清华大学开源软件镜像站、中国科学技术大学镜像站、阿里云镜像站。镜像站的内容和官方完全相同，签名也一样，换成镜像只是换了一个离你更近的“分店”。

!!! warning "考点"
    `.deb` 与 `.rpm`、`dpkg`/`apt` 与 `rpm`/`dnf` 的对应关系，依赖的含义，软件源（仓库）的作用，都是常考的概念题。

## 6.2 软件源与国内镜像 { #62 }

### 6.2.1 看懂软件源配置 { #621 }

Ubuntu 24.04 的软件源写在 `/etc/apt/sources.list.d/ubuntu.sources` 里（老版本 Ubuntu 写在 `/etc/apt/sources.list`，现在那个文件里只剩一段说明）。去掉开头的注释，有用的内容只有两段：

```text
xiaoxu@xinghuo:~$ grep -v '^#' /etc/apt/sources.list.d/ubuntu.sources
Types: deb
URIs: http://archive.ubuntu.com/ubuntu/
Suites: noble noble-updates noble-backports
Components: main universe restricted multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu/
Suites: noble-security
Components: main universe restricted multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
```

| 字段 | 含义 |
|---|---|
| `Types: deb` | 下载编译好的软件包（`deb-src` 是源代码，一般不需要） |
| `URIs` | 软件源服务器的地址，**换源就是改这一行** |
| `Suites` | 版本代号。`noble` 是 Ubuntu 24.04 的代号；`-updates` 是发布后的问题修复，`-backports` 是从新版本移植过来的软件，`-security` 是安全更新 |
| `Components` | 软件分区：`main` 官方支持的自由软件，`universe` 社区维护的软件（tree、htop 都在这里），`restricted` 设备驱动等非自由软件，`multiverse` 有版权限制的软件 |
| `Signed-By` | 验证签名用的公钥 |

两段的区别是：第一段从 `archive.ubuntu.com` 下载普通软件，第二段从 `security.ubuntu.com` 下载安全更新。

### 6.2.2 换成国内镜像 { #622 }

换源只要把 `URIs` 后面的地址换成镜像站的地址。常用的地址有：

| 镜像站 | Ubuntu 软件源地址 |
|---|---|
| 清华大学 | `https://mirrors.tuna.tsinghua.edu.cn/ubuntu/` |
| 中国科学技术大学 | `https://mirrors.ustc.edu.cn/ubuntu/` |
| 阿里云 | `https://mirrors.aliyun.com/ubuntu/` |

改系统配置文件之前，**先备份**。然后可以用 vim 手动改，也可以用第 4 章学的 `sed` 一条命令替换：

```text
xiaoxu@xinghuo:~$ cd /etc/apt/sources.list.d
xiaoxu@xinghuo:/etc/apt/sources.list.d$ sudo cp ubuntu.sources ubuntu.sources.bak
xiaoxu@xinghuo:/etc/apt/sources.list.d$ sudo sed -i 's|http://archive.ubuntu.com/ubuntu|https://mirrors.tuna.tsinghua.edu.cn/ubuntu|' ubuntu.sources
xiaoxu@xinghuo:/etc/apt/sources.list.d$ grep -n '^URIs' ubuntu.sources
33:URIs: https://mirrors.tuna.tsinghua.edu.cn/ubuntu/
41:URIs: http://security.ubuntu.com/ubuntu/
xiaoxu@xinghuo:/etc/apt/sources.list.d$ ls
ubuntu.sources  ubuntu.sources.bak
```

这里只换了第一段，安全更新仍然从官方下载，这样安全补丁最及时（清华镜像站的帮助页面也是这样建议的）。想全部走镜像，把 `security.ubuntu.com` 也替换掉即可。`sed` 的替换命令用 `|` 作分隔符，因为地址里有很多 `/`（第 4 章 4.6 节）。

改完运行 `sudo apt update` 刷新索引。成功时，`Hit` 或 `Get` 后面的地址会变成镜像站：

```text
xiaoxu@xinghuo:~$ sudo apt update
Hit:1 http://security.ubuntu.com/ubuntu noble-security InRelease
Get:2 https://mirrors.tuna.tsinghua.edu.cn/ubuntu noble InRelease [256 kB]
……（格式示意，下载量以实际为准）
```

!!! note "编者说明"
    编写本书用的服务器在境外，访问不到国内镜像站，所以本章 apt 和 pip 的实测输出都来自官方源（`archive.ubuntu.com`、`pypi.org`），除了下载速度和地址，内容和走镜像完全一样。上面换源后的文件内容和下面的报错是实测结果。

**用云服务器的同学**：阿里云、华为云等的 Ubuntu 镜像出厂时已经换成了自家的内网镜像，先用 `grep URIs` 看一眼，一般不需要再换。

### 6.2.3 改错了怎么恢复 { #623 }

改坏软件源最常见的两种情况：

**① 地址写错或网络不通**：`apt update` 会给出 `W:` 开头的警告，说下载失败，但旧的索引还在，系统不会坏：

```text
W: Failed to fetch https://mirrors.tuna.tsinghua.edu.cn/ubuntu/dists/noble/InRelease  Could not resolve 'mirrors.tuna.tsinghua.edu.cn'
W: Failed to fetch https://mirrors.tuna.tsinghua.edu.cn/ubuntu/dists/noble-updates/InRelease  Could not resolve 'mirrors.tuna.tsinghua.edu.cn'
W: Failed to fetch https://mirrors.tuna.tsinghua.edu.cn/ubuntu/dists/noble-backports/InRelease  Could not resolve 'mirrors.tuna.tsinghua.edu.cn'
W: Some index files failed to download. They have been ignored, or old ones used instead.
```

`Could not resolve` 表示连域名都查不到：检查地址拼写，用 `ping mirrors.tuna.tsinghua.edu.cn` 看能否连通（第 9 章详细讲网络排查）。

**② 文件格式写坏**：比如不小心把 `URIs:` 改成了 `URI:`，apt 直接罢工，后面所有的 apt 命令都会报这个错：

```text
xiaoxu@xinghuo:~$ sudo apt update
E: Malformed entry 1 in sources file /etc/apt/sources.list.d/ubuntu.sources (URI)
E: The list of sources could not be read.
```

`Malformed entry 1` 指第 1 段格式不对，括号里是出问题的字段。无论哪种情况，**用备份恢复**最省事：

```bash
sudo cp /etc/apt/sources.list.d/ubuntu.sources.bak /etc/apt/sources.list.d/ubuntu.sources
sudo apt update
```

!!! danger "小心：不要从网上随便复制软件源"
    软件源决定了你的系统从哪里下载程序，而 apt 是以 root 身份安装的。只用发行版官方和知名镜像站的地址；网上的老教程常把 Ubuntu 20.04（focal）、22.04（jammy）的源贴给 24.04（noble）用，版本代号不对会装出一堆冲突的包。

## 6.3 用 apt 管理软件 { #63 }

[**APT**](../../appendix/glossary.md#g-APT "Debian、Ubuntu 的高级包管理工具，能从软件源搜索、下载、安装、升级、卸载软件并自动处理依赖"){ .term }（Advanced Package Tool，高级包管理工具）是 Ubuntu 的包管理器，命令是 `apt`。查询类的命令普通用户就能运行，**安装、卸载、更新会改动系统，要加 `sudo`**。

### 6.3.1 `update` 和 `upgrade`：刷新与升级 { #631 }

这两个词很像，作用完全不同：

```text
xiaoxu@xinghuo:~$ sudo apt update
Hit:1 http://security.ubuntu.com/ubuntu noble-security InRelease
Hit:2 http://archive.ubuntu.com/ubuntu noble InRelease
Hit:3 http://archive.ubuntu.com/ubuntu noble-updates InRelease
Hit:4 http://archive.ubuntu.com/ubuntu noble-backports InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
xiaoxu@xinghuo:~$ sudo apt upgrade
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
Calculating upgrade... Done
0 upgraded, 0 newly installed, 0 to remove and 0 not upgraded.
```

| 命令 | 作用 | 比喻 |
|---|---|---|
| `sudo apt update` | 从软件源下载最新的**索引**，知道有哪些新版本。不装任何软件 | 刷新应用商店的列表 |
| `sudo apt upgrade` | 把已安装的软件**升级**到索引里的新版本 | 点“全部更新” |

`Hit` 表示索引没有变化，`Get` 表示下载了新索引。如果有软件可以升级，最后一行会写 `N packages can be upgraded. Run 'apt list --upgradable' to see them.`。

**习惯：装软件前先 `sudo apt update`**。索引太旧时，apt 会去下载已经被新版本替换掉的旧文件，报 `404 Not Found`。

### 6.3.2 `search` 和 `show`：找软件、看介绍 { #632 }

不知道包名时用 `apt search 关键词`，它会在包名和简介里查找：

```text
xiaoxu@xinghuo:~$ apt search htop
Sorting... Done
Full Text Search... Done
bashtop/noble 0.9.25-1 all
  Resource monitor that shows usage and stats

htop/noble 3.3.0-4build1 amd64
  interactive processes viewer
……
```

每条结果的格式是“包名/所在套件 版本 架构”，下一行是简介。结果很多时，可以接管道 `| less` 或 `| grep` 筛选。

`apt show 包名` 看一个包的详细介绍：

```text
xiaoxu@xinghuo:~$ apt show tree
Package: tree
Version: 2.1.1-2ubuntu3.24.04.2
Priority: optional
Section: universe/utils
Origin: Ubuntu
Maintainer: Ubuntu Developers <ubuntu-devel-discuss@lists.ubuntu.com>
……
Installed-Size: 111 kB
Depends: libc6 (>= 2.38)
Homepage: http://oldmanprogrammer.net/source.php?dir=projects/tree
Download-Size: 47.4 kB
……
```

重点看 `Version`（版本）、`Section`（`universe` 表示社区维护）、`Depends`（依赖什么）、`Download-Size`（要下载多少）和 `Installed-Size`（装好后占多少空间）。

### 6.3.3 `install`：安装 { #633 }

一次可以装多个软件，用空格隔开：

```text
xiaoxu@xinghuo:~$ sudo apt install tree htop
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following additional packages will be installed:
  libnl-3-200 libnl-genl-3-200
Suggested packages:
  lm-sensors lsof strace
The following NEW packages will be installed:
  htop libnl-3-200 libnl-genl-3-200 tree
0 upgraded, 4 newly installed, 0 to remove and 0 not upgraded.
Need to get 286 kB of archives.
After this operation, 775 kB of additional disk space will be used.
Do you want to continue? [Y/n] y
Get:1 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libnl-3-200 amd64 3.7.0-0.3build1.1 [55.7 kB]
Get:2 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 libnl-genl-3-200 amd64 3.7.0-0.3build1.1 [12.2 kB]
Get:3 http://archive.ubuntu.com/ubuntu noble/main amd64 htop amd64 3.3.0-4build1 [171 kB]
Get:4 http://archive.ubuntu.com/ubuntu noble-updates/universe amd64 tree amd64 2.1.1-2ubuntu3.24.04.2 [47.4 kB]
Fetched 286 kB in 0s (977 kB/s)
Selecting previously unselected package libnl-3-200:amd64.
……
Unpacking htop (3.3.0-4build1) ...
……
Setting up tree (2.1.1-2ubuntu3.24.04.2) ...
Setting up libnl-3-200:amd64 (3.7.0-0.3build1.1) ...
Setting up libnl-genl-3-200:amd64 (3.7.0-0.3build1.1) ...
Setting up htop (3.3.0-4build1) ...
Processing triggers for man-db (2.12.0-4build2) ...
```

这段输出值得逐行读懂：

| 输出 | 意思 |
|---|---|
| `additional packages will be installed` | 为了满足依赖，**额外**要装的包。小许只点名了 tree 和 htop，apt 发现 htop 需要 libnl 的两个库 |
| `Suggested packages` | 建议搭配的软件，**不会**自动装 |
| `NEW packages will be installed` | 这次一共新装的包 |
| `Need to get` / `After this operation` | 要下载多少，装好后多占多少硬盘 |
| `Do you want to continue? [Y/n]` | 等你确认。大写的 `Y` 是默认值，直接按回车就是同意；输入 `n` 取消 |
| `Get` → `Unpacking` → `Setting up` | 下载 → 解包 → 配置，三步走完就装好了 |

在脚本里装软件不能停下来等人回答，可以加 `-y` 自动确认：`sudo apt install -y tree`。

装好就能用。tree 用树形显示目录，htop 是彩色的进程查看器（按 `q` 退出，第 7 章细讲）：

```text
xiaoxu@xinghuo:~$ which tree htop
/usr/bin/tree
/usr/bin/htop
```

下面的动画把依赖关系画成一棵树。试试先装 htop 和 nginx，再卸载 htop，看哪些包会变成“没人用”。

<iframe class="sim-frame" src="../../sims/deps-tree/main.html" height="900" loading="lazy" title="依赖关系树"></iframe>

动画：依赖关系树。绿色是这次新装的包，灰色是系统本来就有的；卸载后变成橙色的是当初自动装进来、现在没人用的依赖。终端输出和数字来自编者的实测。
{ .sim-caption }

### 6.3.4 `remove`、`purge`、`autoremove`：卸载 { #634 }

```text
xiaoxu@xinghuo:~$ sudo apt remove htop
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following packages were automatically installed and are no longer required:
  libnl-3-200 libnl-genl-3-200
Use 'sudo apt autoremove' to remove them.
The following packages will be REMOVED:
  htop
0 upgraded, 0 newly installed, 1 to remove and 0 not upgraded.
After this operation, 434 kB disk space will be freed.
Do you want to continue? [Y/n] y
Removing htop (3.3.0-4build1) ...
Processing triggers for man-db (2.12.0-4build2) ...
```

apt 只删了点名的 htop，并且提醒你：当初跟着 htop 自动装进来的 libnl 两个库，现在没有任何软件需要了，可以用 `autoremove` 清理：

```text
xiaoxu@xinghuo:~$ sudo apt autoremove
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following packages will be REMOVED:
  libnl-3-200 libnl-genl-3-200
0 upgraded, 0 newly installed, 2 to remove and 0 not upgraded.
After this operation, 230 kB disk space will be freed.
Do you want to continue? [Y/n] y
Removing libnl-genl-3-200:amd64 (3.7.0-0.3build1.1) ...
Removing libnl-3-200:amd64 (3.7.0-0.3build1.1) ...
Processing triggers for libc-bin (2.39-0ubuntu8.9) ...
```

apt 会记住每个包是你**手动**点名装的，还是为了依赖**自动**装的。`autoremove` 只清理“自动装的、而且现在没人需要”的包，不会动你点名装的软件，也不会动 libc6 这种几百个程序都在用的系统库。

`remove` 和 `purge` 的区别在**配置文件**：

| 命令 | 删程序 | 删配置文件（如 `/etc/nginx`） | 适用 |
|---|---|---|---|
| `sudo apt remove 包名` | ✓ | ✗ 保留 | 以后可能还要装回来，想保留配置 |
| `sudo apt purge 包名` | ✓ | ✓ 一起删除 | 彻底不要了，或者配置改乱了想从头来 |
| `sudo apt autoremove` | 清理没人用的自动安装包 | — | 卸载软件之后顺手运行 |

用 `remove` 卸载后，`dpkg -l` 里这个包的状态会从 `ii` 变成 `rc`（removed, config-files remain，程序删了、配置还在）。下面是卸载 nginx 后的样子：

```text
xiaoxu@xinghuo:~$ dpkg -l | grep nginx
rc  nginx-common                    1.24.0-2ubuntu7.19                all          small, powerful, scalable web/proxy server - common files
xiaoxu@xinghuo:~$ ls /etc/nginx | head -3
fastcgi.conf
fastcgi_params
koi-utf
xiaoxu@xinghuo:~$ sudo apt purge nginx-common
……
xiaoxu@xinghuo:~$ ls /etc/nginx
ls: cannot access '/etc/nginx': No such file or directory
```

!!! danger "小心：卸载前看清楚 REMOVED 列表"
    卸载一个基础库时，所有依赖它的软件都会被一起删除。确认提示前，**一定要看一眼 `The following packages will be REMOVED` 下面列了哪些包**；列表很长、或者出现 `WARNING: The following essential packages will be removed`，立刻输入 `n` 取消。

### 6.3.5 查询已安装的软件 { #635 }

apt 底层用的是 `dpkg`，它管理本机已经装好的包，查询很方便：

| 命令 | 作用 |
|---|---|
| `dpkg -l` | 列出所有已安装的包（l = list），常配合 `grep` |
| `dpkg -L 包名` | 这个包装了哪些文件（L = list files） |
| `dpkg -S 文件` | 这个文件属于哪个包（S = search） |
| `apt list --installed` | 也是列出已安装的包，格式更短 |
| `apt list --upgradable` | 哪些包可以升级 |

```text
xiaoxu@xinghuo:~$ dpkg -l | grep -E 'tree|htop|nginx'
ii  htop                            3.3.0-4build1                     amd64        interactive processes viewer
ii  nginx                           1.24.0-2ubuntu7.19                amd64        small, powerful, scalable web/proxy server
ii  nginx-common                    1.24.0-2ubuntu7.19                all          small, powerful, scalable web/proxy server - common files
ii  tree                            2.1.1-2ubuntu3.24.04.2            amd64        displays an indented directory tree, in color
xiaoxu@xinghuo:~$ dpkg -L tree
/.
/usr
/usr/bin
/usr/bin/tree
/usr/share
/usr/share/doc
/usr/share/doc/tree
/usr/share/doc/tree/README.gz
/usr/share/doc/tree/TODO
/usr/share/doc/tree/changelog.Debian.gz
/usr/share/doc/tree/copyright
/usr/share/man
/usr/share/man/man1
/usr/share/man/man1/tree.1.gz
xiaoxu@xinghuo:~$ dpkg -S /usr/bin/htop
htop: /usr/bin/htop
```

`dpkg -l` 第一列的 `ii` 表示“要求安装、已经装好”。`dpkg -L tree` 显示 tree 只装了一个程序 `/usr/bin/tree`，外加说明文档和 man 手册，这正好对应第 3 章讲的目录结构：程序放 `/usr/bin`，文档放 `/usr/share`。

`apt-cache depends 包名` 可以查一个包依赖哪些包，动画里的依赖关系就是这样查出来的：

```text
xiaoxu@xinghuo:~$ apt-cache depends htop
htop
  Depends: libc6
  Depends: libncursesw6
  Depends: libnl-3-200
  Depends: libnl-genl-3-200
  Depends: libtinfo6
  Suggests: lm-sensors
  Suggests: lsof
  Suggests: strace
```

### 6.3.6 安装下载好的 `.deb` 文件 { #636 }

有些软件（如某些浏览器、聊天软件、国产办公软件）不在软件源里，官网提供 `.deb` 安装包下载。装这种包，推荐用 `apt install` 加**文件路径**（注意前面的 `./`），apt 会顺便把缺的依赖从软件源里补齐：

```bash
sudo apt install ./下载的文件名.deb       # ← 改这里；必须写成路径，只写文件名会被当成包名
```

也可以用底层的 `dpkg -i`，但它**不会**自动装依赖，缺依赖时会报错，还要再运行 `sudo apt -f install` 补上。下面是编者用 `apt download tree` 下载 tree 的安装包后，用 `dpkg -i` 安装的过程（tree 只依赖系统早就有的 libc6，所以没有报错）：

```text
xiaoxu@xinghuo:/tmp$ ls -l tree*.deb
-rw-r--r-- 1 xiaoxu xiaoxu 47360 Oct 31  2025 tree_2.1.1-2ubuntu3.24.04.2_amd64.deb
xiaoxu@xinghuo:/tmp$ sudo dpkg -i tree_2.1.1-2ubuntu3.24.04.2_amd64.deb
Selecting previously unselected package tree.
(Reading database ... 30394 files and directories currently installed.)
Preparing to unpack tree_2.1.1-2ubuntu3.24.04.2_amd64.deb ...
Unpacking tree (2.1.1-2ubuntu3.24.04.2) ...
Setting up tree (2.1.1-2ubuntu3.24.04.2) ...
Processing triggers for man-db (2.12.0-4build2) ...
```

`.deb` 的文件名包含了包名、版本和架构：`tree_2.1.1-2ubuntu3.24.04.2_amd64.deb`。`amd64` 适用于常见的 Intel、AMD 电脑，`arm64` 适用于 ARM 服务器（如华为鲲鹏）和苹果 M 系列芯片的虚拟机，下载时要选对。

!!! warning "考点"
    `apt update` 与 `apt upgrade` 的区别；`apt install`、`remove`、`purge`、`autoremove`、`search`、`show` 的作用；`dpkg -l`、`-L`、`-S`、`-i` 的作用；安装、卸载要用 `sudo`。常以“写出完成某任务的命令”的形式考查。

## 6.4 openEuler 怎么装软件：rpm 与 dnf { #64 }

openEuler 属于 Red Hat 家族，软件包是 `.rpm` 格式，底层工具是 `rpm`，上层工具是 [**DNF**](../../appendix/glossary.md#g-DNF "openEuler、Fedora、RHEL 等 rpm 系发行版的包管理器，是 yum 的新一代，命令用法与 yum 基本相同"){ .term }。DNF 是老工具 yum 的新一代，在 openEuler 上 `yum` 只是指向 `dnf` 的一个链接，两个名字都能用：

```text
[root@xinghuo-oe /]# ls -l /usr/bin/yum /usr/bin/dnf
lrwxrwxrwx 1 root root 5 Sep  3  2024 /usr/bin/dnf -> dnf-3
lrwxrwxrwx 1 root root 5 Sep  3  2024 /usr/bin/yum -> dnf-3
```

!!! note "编者说明"
    本节的输出来自 openEuler 24.03 LTS 官方容器镜像。编者的环境访问不到 openEuler 软件源，所以 `rpm` 查询、`dnf repolist` 是实测输出，需要联网的 `dnf install` 只列出命令格式，实际输出请在实验 6-3 中自己观察。

**对照表**（左右两列做的是同一件事）：

| 任务 | Ubuntu | openEuler |
|---|---|---|
| 刷新索引 | `sudo apt update` | `sudo dnf makecache`（dnf 会自动刷新，一般可省略） |
| 升级全部软件 | `sudo apt upgrade` | `sudo dnf upgrade`（或 `dnf update`） |
| 搜索 | `apt search htop` | `dnf search htop` |
| 看介绍 | `apt show tree` | `dnf info tree` |
| 安装 | `sudo apt install tree` | `sudo dnf install tree` |
| 卸载 | `sudo apt remove tree` | `sudo dnf remove tree` |
| 清理没人用的依赖 | `sudo apt autoremove` | `sudo dnf autoremove` |
| 列出已安装 | `dpkg -l` | `rpm -qa` 或 `dnf list installed` |
| 包装了哪些文件 | `dpkg -L tree` | `rpm -ql tree` |
| 文件属于哪个包 | `dpkg -S /usr/bin/ls` | `rpm -qf /usr/bin/ls` |
| 装下载好的包 | `sudo apt install ./x.deb` | `sudo dnf install ./x.rpm`（或 `rpm -ivh x.rpm`） |
| 软件源配置 | `/etc/apt/sources.list.d/` | `/etc/yum.repos.d/*.repo` |

`rpm` 的查询参数都以 `-q`（query）开头，后面跟一个字母：`a` 全部、`i` 信息、`l` 文件列表、`f` 文件属于谁。在 openEuler 容器里实测：

```text
[root@xinghuo-oe /]# rpm -qa | wc -l
135
[root@xinghuo-oe /]# rpm -qa | grep -E '^(bash|python3)-[0-9]'
bash-5.2.15-9.oe2403.x86_64
python3-3.11.6-26.oe2403.x86_64
[root@xinghuo-oe /]# rpm -qi bash | head -4
Name        : bash
Version     : 5.2.15
Release     : 9.oe2403
Architecture: x86_64
[root@xinghuo-oe /]# rpm -qf /usr/bin/ls
coreutils-9.4-17.oe2403.x86_64
[root@xinghuo-oe /]# dnf repolist
repo id                                 repo name
EPOL                                    EPOL
EPOL-update                             EPOL-update
OS                                      OS
debuginfo                               debuginfo
everything                              everything
source                                  source
update                                  update
update-source                           update-source
```

几点值得注意：

- 包名里的 `oe2403` 表示这是为 openEuler 24.03 编译的包；
- openEuler 24.03 自带的 Python 是 3.11，Ubuntu 24.04 是 3.12，不同发行版同一个软件的版本常常不一样；
- 软件源配置在 `/etc/yum.repos.d/openEuler.repo`，每段一个仓库，`baseurl` 是地址，换国内镜像同样是改这一行。openEuler 官方源 `repo.openeuler.org` 本身就在国内，一般不用换；
- 容器里是 root 用户，提示符是 `#`；在虚拟机里用普通用户时，安装、卸载同样要加 `sudo`。

!!! note "openEuler 怎么做"
    装 tree 和 htop：`sudo dnf install tree htop`，dnf 列出要装的包和大小后会问 `Is this ok [y/N]:`，注意这里大写的是 `N`，**直接回车等于取消**，要输入 `y`。看软件源：`dnf repolist`；把一个 `.rpm` 文件装上：`sudo rpm -ivh 文件名.rpm`（i 安装、v 显示过程、h 显示进度条），升级用 `-Uvh`，卸载用 `rpm -e 包名`。

!!! cert "证书考点 · HCIA-openEuler · 软件安装与服务管理"
    rpm 包的命名规则，`rpm -ivh`、`-Uvh`、`-e`、`-qa`、`-qi`、`-ql`、`-qf`，dnf（yum）的 `install`、`remove`、`search`、`info`、`list`、`repolist`、`makecache`，`/etc/yum.repos.d/` 下 repo 文件的格式，以及源码编译安装的三步，属于“系统配置—软件安装”部分。详见[证书考点对照](../../certificate.md)。

## 6.5 为 AI 应用准备 Python 环境 { #65 }

### 6.5.1 系统自带的 Python { #651 }

Ubuntu 24.04 自带 Python 3.12，命令是 `python3`，**没有 `python` 这个命令**：

```text
xiaoxu@xinghuo:~$ python3 --version
Python 3.12.3
xiaoxu@xinghuo:~$ which python3
/usr/bin/python3
xiaoxu@xinghuo:~$ python
Command 'python' not found, did you mean:
  command 'python3' from deb python3
  command 'python' from deb python-is-python3
```

Ubuntu 很贴心地告诉你：要么用 `python3`，要么装 `python-is-python3` 这个包，让 `python` 也指向 `python3`。本书统一用 `python3`；进入虚拟环境后，`python` 就有了（6.5.3 节）。

系统自带的 Python 是 Ubuntu 的“零件”，apt、命令找不到时的提示等不少系统工具都是用它写的。所以，**不要乱动系统的 Python**。

### 6.5.2 为什么不要用 `sudo pip` { #652 }

Python 的第三方库（比如网页框架 Flask、深度学习框架 PyTorch）不在 apt 里，而是用 Python 自己的包管理器 **pip** 从 PyPI（Python 的软件源）下载。小许直接用 pip 装 Flask，被拒绝了：

```text
xiaoxu@xinghuo:~$ pip install flask
error: externally-managed-environment

× This environment is externally managed
╰─> To install Python packages system-wide, try apt install
    python3-xyz, where xyz is the package you are trying to
    install.

    If you wish to install a non-Debian-packaged Python package,
    create a virtual environment using python3 -m venv path/to/venv.
    Then use path/to/venv/bin/python and path/to/venv/bin/pip. Make
    sure you have python3-full installed.
    ……
note: If you believe this is a mistake, please contact your Python installation or OS distribution provider. You can override this, at the risk of breaking your Python installation or OS, by passing --break-system-packages.
hint: See PEP 668 for the detailed specification.
```

（如果提示 `pip: command not found`，说明还没装 pip，先 `sudo apt install python3-pip`。）

这是 Ubuntu 24.04 的保护措施：系统的 Python 由 apt 管理（“externally managed”，外部管理），不允许 pip 往里面装东西，因为 pip 装的版本可能和 apt 装的冲突，把系统工具弄坏。报错里给了正确的做法：**建一个虚拟环境**。

!!! danger "小心：不要 `sudo pip install`，也不要加 `--break-system-packages`"
    网上很多老教程写着 `sudo pip install xxx`。这样做会以 root 身份往系统目录里装库，轻则不同项目要的版本互相打架，重则覆盖系统工具依赖的库，导致 apt 本身出错。报错里提到的 `--break-system-packages` 参数，名字已经说明了后果：**破坏系统包**。正确做法只有一个：每个项目一个虚拟环境。

### 6.5.3 用 venv 建虚拟环境 { #653 }

[**虚拟环境**](../../appendix/glossary.md#g-虚拟环境 "为一个项目单独准备的 Python 运行环境，有自己的 python、pip 和第三方库，与系统和其他项目互不影响"){ .term }（virtual environment）是为一个项目单独准备的“小房间”：里面有自己的 `python`、`pip` 和第三方库，装什么、删什么都不影响系统和别的项目。它就是一个普通目录，不需要 sudo，删掉目录就彻底没了。

Ubuntu 上建虚拟环境要先装 `python3-venv`，不装会报错：

```text
xiaoxu@xinghuo:~/xinghuo$ python3 -m venv venv
The virtual environment was not created successfully because ensurepip is not
available.  On Debian/Ubuntu systems, you need to install the python3-venv
package using the following command.

    apt install python3.12-venv

You may need to use sudo with that command.  After installing the python3-venv
package, recreate your virtual environment.

Failing command: /home/xiaoxu/xinghuo/venv/bin/python3
```

照提示装好（`python3-venv` 会自动带上 `python3.12-venv`），删掉建了一半的目录，重新建：

```text
xiaoxu@xinghuo:~/xinghuo$ sudo apt install python3-venv
……
The following NEW packages will be installed:
  python3-pip-whl python3-setuptools-whl python3-venv python3.12-venv
……
xiaoxu@xinghuo:~/xinghuo$ rm -rf venv
xiaoxu@xinghuo:~/xinghuo$ python3 -m venv venv
xiaoxu@xinghuo:~/xinghuo$ ls venv venv/bin
venv:
bin  include  lib  lib64  pyvenv.cfg

venv/bin:
Activate.ps1  activate.csh   pip   pip3.12  python3
activate      activate.fish  pip3  python   python3.12
```

`python3 -m venv venv` 的意思是：用 `python3` 运行 `venv` 模块，建一个名叫 `venv` 的虚拟环境目录（第二个 `venv` 是目录名，可以随便起，习惯叫 `venv` 或 `.venv`）。

建好后要**激活**才能用。激活就是运行 `source venv/bin/activate`，提示符前面会多出 `(venv)`：

```text
xiaoxu@xinghuo:~/xinghuo$ source venv/bin/activate
(venv) xiaoxu@xinghuo:~/xinghuo$ which python pip
/home/xiaoxu/xinghuo/venv/bin/python
/home/xiaoxu/xinghuo/venv/bin/pip
(venv) xiaoxu@xinghuo:~/xinghuo$ python --version
Python 3.12.3
(venv) xiaoxu@xinghuo:~/xinghuo$ deactivate
xiaoxu@xinghuo:~/xinghuo$ which python3
/usr/bin/python3
```

激活后，`python` 和 `pip` 都指向虚拟环境里的那一份（还记得第 2 章的 PATH 吗？激活就是把 `venv/bin` 放到了 PATH 最前面）。`deactivate` 退出，恢复成系统的 Python。

!!! tip "每次打开新终端都要重新激活"
    激活只对当前这个终端有效。关掉终端再打开，提示符前面没有 `(venv)` 了，要再 `source ~/xinghuo/venv/bin/activate`。忘了激活就 `pip install`，又会看到 6.5.2 节的 `externally-managed-environment` 报错，这时它其实在提醒你“还没进小房间”。

### 6.5.4 pip 换源和 requirements.txt { #654 }

pip 默认从国外的 pypi.org 下载，国内可以换成镜像。`pip config set` 会把设置写进你自己的配置文件，以后每次都生效（不用 sudo）：

```text
(venv) xiaoxu@xinghuo:~/xinghuo$ pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
Writing to /home/xiaoxu/.config/pip/pip.conf
```

常用的 PyPI 镜像还有阿里云 `https://mirrors.aliyun.com/pypi/simple/`、中科大 `https://mirrors.ustc.edu.cn/pypi/simple/`。想改回官方源，运行 `pip config unset global.index-url`。只想这一次临时用镜像，可以在命令后面加 `-i 镜像地址`。

一个项目要用哪些库、什么版本，习惯写在项目目录的 `requirements.txt` 里，一行一个。情感分析应用的依赖清单是：

```text
(venv) xiaoxu@xinghuo:~/xinghuo/app$ cat requirements.txt
flask==3.1.2
gunicorn==23.0.0
```

`==` 后面是版本号，写死版本可以保证在谁的电脑上装出来都一样。`pip install -r requirements.txt` 按清单一次装好：

```text
(venv) xiaoxu@xinghuo:~/xinghuo/app$ pip install -r requirements.txt
Collecting flask==3.1.2 (from -r requirements.txt (line 1))
  Downloading flask-3.1.2-py3-none-any.whl.metadata (3.2 kB)
Collecting gunicorn==23.0.0 (from -r requirements.txt (line 2))
  Downloading gunicorn-23.0.0-py3-none-any.whl.metadata (4.4 kB)
Collecting blinker>=1.9.0 (from flask==3.1.2->-r requirements.txt (line 1))
……
Downloading flask-3.1.2-py3-none-any.whl (103 kB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 103.3/103.3 kB 21.1 MB/s eta 0:00:00
……
Installing collected packages: packaging, markupsafe, itsdangerous, click, blinker, werkzeug, jinja2, gunicorn, flask
Successfully installed blinker-1.9.0 click-8.5.0 flask-3.1.2 gunicorn-23.0.0 itsdangerous-2.2.0 jinja2-3.1.6 markupsafe-3.0.4 packaging-26.3 werkzeug-3.1.9
```

和 apt 一样，pip 也会自动处理依赖：清单里只写了 2 个库，实际装了 9 个。看最后一行 `Successfully installed` 就知道成功了。

| 命令 | 作用 |
|---|---|
| `pip install 库名` | 装一个库，可写 `库名==版本` |
| `pip install -r requirements.txt` | 按清单装 |
| `pip list` | 列出当前环境装了哪些库 |
| `pip freeze > requirements.txt` | 把当前环境的库和版本导出成清单，给别人用 |
| `pip uninstall 库名` | 卸载 |

```text
(venv) xiaoxu@xinghuo:~/xinghuo/app$ pip list
Package      Version
------------ -------
blinker      1.9.0
click        8.5.0
Flask        3.1.2
gunicorn     23.0.0
itsdangerous 2.2.0
Jinja2       3.1.6
MarkupSafe   3.0.4
packaging    26.3
pip          24.0
Werkzeug     3.1.9
```

### 6.5.5 运行情感分析应用 { #655 }

随书源码的 `labs/app/` 就是星火小组的情感分析应用，把它复制到 `~/xinghuo/app`（获取随书源码的方法见附录 B）：

```text
xiaoxu@xinghuo:~/xinghuo$ tree app
app
├── README.md
├── app.py
├── model
│   └── lexicon.json
└── requirements.txt
```

`app.py` 是程序，`model/lexicon.json` 是一个用词典做的简易“模型”，`requirements.txt` 是依赖清单。激活虚拟环境、装好依赖后运行：

```text
(venv) xiaoxu@xinghuo:~/xinghuo/app$ python app.py
 * Serving Flask app 'app'
 * Debug mode: off
WARNING: This is a development server. Do not use it in a production deployment. Use a production WSGI server instead.
 * Running on http://127.0.0.1:8000
Press CTRL+C to quit
```

程序在前台运行，终端被它占住了。`Running on http://127.0.0.1:8000` 表示它在本机的 8000 端口等待访问。那条 `WARNING` 说这是开发用的简易服务器，正式上线要换成 gunicorn，这是第 7 章的事。

**再开一个终端**（WSL 里在 Windows 终端点“+”号再开一个 Ubuntu 标签页），用 `curl` 访问它。`curl` 是命令行里的“浏览器”，能发网络请求并显示结果：

```text
xiaoxu@xinghuo:~$ curl localhost:8000/health
{"model":"v2","pid":2871,"status":"ok"}
xiaoxu@xinghuo:~$ curl -X POST localhost:8000/api/predict -H "Content-Type: application/json" -d '{"text":"这款耳机音质很好，佩戴也舒服"}'
{"label":"positive","model":"v2","score":3,"text":"这款耳机音质很好，佩戴也舒服"}
xiaoxu@xinghuo:~$ curl -X POST localhost:8000/api/predict -H "Content-Type: application/json" -d '{"text":"物流太慢了，包装也有破损"}'
{"label":"negative","model":"v2","score":-3,"text":"物流太慢了，包装也有破损"}
```

`/health` 是“健康检查”地址，返回 `status: ok` 说明服务正常；`/api/predict` 是分析接口，`label` 为 `positive` 是好评，`negative` 是差评。不用看懂 `-X POST`、`-H`、`-d` 这些参数，照着复制即可（第 9 章再讲）。

在 WSL 里，Windows 的浏览器也能直接打开 `http://localhost:8000`，看到一个输入评论、点“分析”的网页。

回到第一个终端，可以看到每次访问都打印了一行记录；程序还把运行日志写进了 `app.log`：

```text
xiaoxu@xinghuo:~/xinghuo/app$ cat app.log
2026-11-01 13:38:33 INFO 服务启动，模型 /home/xiaoxu/xinghuo/app/model/lexicon.json（版本 v2），PID 2871
2026-11-01 13:38:34 INFO predict len=14 label=positive score=3 cost=0.0ms
2026-11-01 13:38:34 INFO predict len=12 label=negative score=-3 cost=0.0ms
```

按 `Ctrl+C` 停止程序。现在的问题是：关掉终端程序就停了，服务器重启后也不会自己起来。第 7 章会把它做成系统服务。

!!! note "openEuler 怎么做"
    openEuler 24.03 自带 Python 3.11，`venv` 模块已经包含在 `python3` 包里，不用另装；pip 要 `sudo dnf install python3-pip`。建环境、激活、`pip install` 的命令完全相同。

## 6.6 装一个网页服务器：Nginx { #66 }

Nginx（读作 engine-x）是最常用的网页服务器之一。在星火小组的方案里，用户的浏览器先访问 Nginx，Nginx 再把请求转给后面的情感分析应用（这叫**反向代理**，第 9 章配置）。这一节先把它装上、跑起来。

```text
xiaoxu@xinghuo:~$ sudo apt install nginx
……
The following additional packages will be installed:
  nginx-common
Suggested packages:
  fcgiwrap nginx-doc ssl-cert
The following NEW packages will be installed:
  nginx nginx-common
0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.
Need to get 570 kB of archives.
After this operation, 1602 kB of additional disk space will be used.
……
```

Ubuntu 上装好服务类软件后，apt 会**自动启动**它，并设置成开机自启。用 `systemctl status` 看看它的状态（第 7 章细讲，这里只看第三行的 `active (running)`）：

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

按 `q` 退出。如果显示的不是 `active (running)`，运行 `sudo systemctl start nginx` 启动它。

在服务器上用 `curl -I` 只看网页的“头部信息”：

```text
xiaoxu@xinghuo:~$ curl -I http://localhost
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)
Date: Sun, 01 Nov 2026 05:36:38 GMT
Content-Type: text/html
Content-Length: 615
……
```

`200 OK` 表示访问成功，`Server` 一行说明是 Nginx 在回应。在 WSL 中，直接用 Windows 的浏览器打开 `http://localhost`，就能看到 Nginx 的欢迎页 “Welcome to nginx!”；在虚拟机或云服务器上，把 `localhost` 换成服务器的 IP 地址（云服务器还要在安全组里放行 80 端口，第 9 章讲）。

Nginx 的配置在 `/etc/nginx/`，网页文件默认放在 `/var/www/html/`。欢迎页就是那里的 `index.nginx-debian.html`。在这个目录下放一个 `index.html`，它会优先显示：

```text
xiaoxu@xinghuo:~$ echo "<h1>星火 AI 小组</h1>" | sudo tee /var/www/html/index.html
<h1>星火 AI 小组</h1>
xiaoxu@xinghuo:~$ curl -s localhost
<h1>星火 AI 小组</h1>
xiaoxu@xinghuo:~$ ls -l /var/www/html
total 8
-rw-r--r-- 1 root root  26 Nov  1 13:43 index.html
-rw-r--r-- 1 root root 615 Nov  1 09:48 index.nginx-debian.html
```

为什么用 `sudo tee` 而不是 `sudo echo ... > 文件`？因为 `>` 重定向是当前 Shell（小许自己的身份）做的，`sudo` 只管到 `echo`，往 root 的目录里写照样被拒绝：

```text
xiaoxu@xinghuo:~$ sudo echo hi > /var/www/html/x.html
bash: /var/www/html/x.html: Permission denied
```

`tee` 的作用是把收到的内容既写进文件、又显示在屏幕上；`sudo tee` 让写文件的 `tee` 以 root 身份运行，就能写进去了。以后要用 sudo 往文件里写内容，都用 `| sudo tee 文件`（追加用 `| sudo tee -a 文件`）。

为什么 `index.html` 会优先？`/etc/nginx/sites-enabled/default` 里有这样一行：`index index.html index.htm index.nginx-debian.html;`，Nginx 按顺序找，找到哪个就显示哪个。

## 6.7 其他安装方式（了解） { #67 }

### 6.7.1 源码编译 { #671 }

开源软件都公开了源代码。当软件源里的版本太旧、或需要特殊的编译选项时，可以下载源代码自己编译。经典的三步是：

```bash
./configure                # 检查系统环境、生成编译配置（可加 --prefix=/opt/软件名 指定安装位置）
make                       # 编译，把源代码变成可执行程序，可能要几分钟到几小时
sudo make install          # 把编译好的文件复制到系统目录
```

编译前要先装编译工具：Ubuntu 是 `sudo apt install build-essential`，openEuler 是 `sudo dnf install gcc make`。常见的困难是 `configure` 报缺这个库、缺那个库（就是手动处理依赖），而且装好后包管理器不知道它的存在，卸载和升级都得自己来。所以，**除非必要，不用源码编译**。

### 6.7.2 官方安装脚本与二进制包 { #672 }

有些软件官网给出一行安装命令，形如 `curl -fsSL https://某网站/install.sh | sh`：下载一个脚本，直接交给 Shell 执行。这很方便，但脚本里写了什么、会不会 `sudo` 做些什么，你并不知道。**只对官方网站明确给出的命令这样做**；更稳妥的做法是先下载脚本，用 `less` 看过再运行。

还有一些软件提供编译好的压缩包（如 `xxx-linux-x64.tar.gz`），解压后就能用，常放在 `/opt` 下（第 3 章）。

### 6.7.3 Snap { #673 }

Snap 是 Ubuntu 推出的另一种软件包格式，每个软件自带所有依赖，命令是 `sudo snap install 软件名`。它适合桌面软件；服务器上用得不多，WSL 中也可能不能正常使用。本书不用 Snap。

## 6.8 容器入门与 iSula { #68 }

### 6.8.1 容器是什么 { #681 }

小周在自己电脑上能跑的程序，到了服务器上常常跑不起来：Python 版本不一样、少了某个库、配置文件路径不同……“在我电脑上明明是好的”是软件行业最常听到的一句话。

[**容器**](../../appendix/glossary.md#g-容器 "把应用程序和它需要的全部运行环境打包在一起、与系统其他部分隔离运行的技术；镜像是模板，容器是运行起来的实例"){ .term }的办法是：把程序**连同它需要的整个运行环境**（Python、库、配置文件）打包成一个**镜像**，在任何装了容器引擎的 Linux 上运行，效果都一样。运行起来的镜像就叫**容器**。

| | 软件包（apt/dnf） | 容器 |
|---|---|---|
| 装的是什么 | 一个软件，依赖由系统提供 | 一个软件 + 它的整个运行环境 |
| 和系统的关系 | 装进系统，和别的软件共用库 | 隔离运行，自带库，不影响系统 |
| 比喻 | 往家里添一件家具 | 搬来一个装修好的集装箱 |
| 体积 | 小（几十 KB 到几 MB） | 大（几十 MB 到几 GB） |
| 适合 | 系统工具、基础服务 | 发布和部署应用、保证环境一致 |

镜像和容器的关系，就像安装光盘和装好的电脑：一个镜像可以运行出很多个容器。

最有名的容器引擎是 Docker。openEuler 自带一个国产的轻量级容器引擎 **iSula**（服务程序叫 iSulad），命令和 Docker 几乎一样，只是把 `docker` 换成 `isula`。容器的原理、镜像制作和集群编排，是《云计算及应用》课的内容，这里只认识最基本的几条命令。

### 6.8.2 iSula 基本命令 { #682 }

在 openEuler 上，iSula 也用 dnf 安装，装好后启动服务：

```bash
sudo dnf install iSulad                   # 安装容器引擎
sudo systemctl enable --now isulad        # 启动服务并设为开机自启（第 7 章讲 systemctl）
sudo isula version                        # 查看版本，能显示客户端和服务端信息说明装好了
```

基本用法（格式示意，具体选项和输出以 openEuler 官方文档为准）：

| 命令 | 作用 | Docker 中对应 |
|---|---|---|
| `sudo isula pull openeuler/openeuler:24.03-lts` | 从镜像仓库下载镜像 | `docker pull` |
| `sudo isula images` | 列出本机的镜像 | `docker images` |
| `sudo isula run -it openeuler/openeuler:24.03-lts bash` | 用镜像启动一个容器，并进入里面的 bash | `docker run` |
| `sudo isula ps -a` | 列出容器（`-a` 包括已停止的） | `docker ps` |
| `sudo isula stop 容器ID` / `sudo isula rm 容器ID` | 停止 / 删除容器 | `docker stop` / `docker rm` |
| `sudo isula rmi 镜像名` | 删除镜像 | `docker rmi` |

进入容器后，提示符会变成 `[root@一串容器ID /]#`，这是一个独立的小 Linux，在里面装软件、删文件都不影响外面的系统，`exit` 退出。本节前面 openEuler 的 `rpm`、`dnf` 输出，就是编者在 openEuler 容器里运行得到的。

拉取镜像需要能访问镜像仓库，国内网络常需要配置镜像加速地址，写在 iSulad 的配置文件 `/etc/isulad/daemon.json` 的 `registry-mirrors` 里，具体地址以 openEuler 官方文档为准。

!!! cert "证书考点 · HCIA-openEuler · 原生容器引擎 iSula"
    容器与镜像的概念、容器与虚拟机的区别、iSula 的安装（`dnf install iSulad`）与服务启动，以及 `isula pull`、`images`、`run`、`ps`、`stop`、`rm`、`rmi` 等基本命令，属于“原生容器引擎 iSula”部分（考试大纲中约占 13%）。本书只做入门介绍，建议考证的同学按实验 6-3 在 openEuler 上实际操作一遍，再看 openEuler 官方文档中“容器”一章。详见[证书考点对照](../../certificate.md)。

## 6.9 本章常见问题对照 { #69 }

| 现象 | 原因 | 解决 |
|---|---|---|
| `E: Unable to locate package xxx` | 包名写错；或者从没运行过 `apt update`，索引里还没有这个包 | 先 `sudo apt update`，再用 `apt search` 查准确的包名 |
| `E: Could not open lock file /var/lib/dpkg/lock-frontend - open (13: Permission denied)`，下一行 `are you root?` | 安装没加 `sudo` | 前面加 `sudo` |
| `Waiting for cache lock: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process …` | 另一个 apt 正在运行（可能是系统在后台自动更新） | 等几分钟再试，不要删锁文件；第 7 章学习查看是哪个进程 |
| `W: Failed to fetch ... Could not resolve` | 网络不通或镜像地址写错 | 检查网络和地址拼写，必要时用备份恢复 |
| `E: Malformed entry ... in sources file` | 软件源文件格式写坏了 | 用备份恢复 `ubuntu.sources` |
| 下载很慢或卡住 | 官方源在国外 | 换国内镜像（6.2.2 节） |
| `python: command not found` | Ubuntu 只有 `python3` | 用 `python3`；或在虚拟环境里用 `python` |
| `error: externally-managed-environment` | 在系统 Python 上用 pip | 建虚拟环境并激活后再装 |
| `ensurepip is not available` | 没装 `python3-venv` | `sudo apt install python3-venv`，删掉建了一半的目录重建 |
| 刚装好的库 `import` 时报 `ModuleNotFoundError` | 装库和运行程序不在同一个环境（比如忘了激活） | 激活虚拟环境，用 `which python` 确认 |
| `curl: (7) Failed to connect to localhost port 80 after 0 ms: Couldn't connect to server` | Nginx 没在运行 | `sudo systemctl start nginx`，再看 `systemctl status nginx` |

## 6.10 AI 与 Linux：GPU 驱动和 CUDA 为什么总装不上 { #610 }

训练深度学习模型要用 NVIDIA 的 GPU（显卡）。让 PyTorch 等框架用上 GPU，要有三层软件，**版本必须对得上**：

| 层 | 是什么 | 谁来装 |
|---|---|---|
| NVIDIA 驱动 | 让操作系统能控制显卡 | 管理员，用 `sudo apt install nvidia-driver-版本号` 或 `ubuntu-drivers install` |
| CUDA | NVIDIA 的 GPU 计算平台（运行库） | 用 pip 装 PyTorch 时，会自带它需要的 CUDA 运行库 |
| 深度学习框架 | PyTorch、飞桨等 | 每个人在自己的虚拟环境里用 pip 装 |

最常见的坑是：框架要求的 CUDA 版本比驱动支持的新。驱动越新，支持的 CUDA 版本越高；第 8 章的 `nvidia-smi` 右上角会显示 `CUDA Version`，那是这个驱动**最高**支持的 CUDA 版本。装框架前，先去框架官网的安装页面，按自己的 CUDA 版本选择对应的安装命令（往往是一行带 `--index-url` 的 pip 命令）。

对本课程的同学来说，记住三点就够了：

1. 学校和公司的 GPU 服务器，驱动由管理员装好，**不要自己乱装、乱卸驱动**，装错了整台机器的 GPU 都可能用不了；
2. 框架装在自己的虚拟环境里，不同项目要不同版本的 PyTorch，就建不同的虚拟环境，这正是 6.5 节的意义；
3. 在 WSL2 中使用 GPU，只需要在 **Windows** 上装好 NVIDIA 驱动，Ubuntu 里不要再装 Linux 版驱动。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 6-1 | ★ 必做 | 20 分钟 | 换源并安装工具：换国内镜像，装 tree、htop、tldr、nginx |
    | 实验 6-2 | ★ 必做 | 25 分钟 | 为 AI 应用准备 Python 环境：虚拟环境、pip 换源、按清单装依赖，运行情感分析应用 |
    | 实验 6-3 | ☆ 选做 | 30 分钟 | openEuler 上的 dnf 与 iSula |

    本章要联网下载软件。运行结果是编者在 Ubuntu 24.04 上实际运行得到的，版本号、下载量和时间以你的电脑为准；编者的环境访问不到国内镜像站，所以输出里的地址是官方源。

### 实验 6-1 ★ 换源并安装工具 { #6-1 }

**实验目的**

1. 能读懂并修改 Ubuntu 24.04 的软件源配置，改错时会恢复；
2. 会用 `apt update`、`search`、`show`、`install`、`remove`、`autoremove` 管理软件；
3. 会用 `dpkg -l`、`-L`、`-S` 查询已安装的软件。

**实验环境**：Ubuntu 24.04（WSL、虚拟机或云服务器），能上网，当前用户能使用 sudo。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：

1. **看软件源。** 运行 `grep -v '^#' /etc/apt/sources.list.d/ubuntu.sources`，记下第一段的 `URIs`。如果已经是国内或云服务商的镜像，跳到第 3 步。
2. **备份并换源。**

    ```bash
    cd /etc/apt/sources.list.d
    sudo cp ubuntu.sources ubuntu.sources.bak
    sudo sed -i 's|http://archive.ubuntu.com/ubuntu|https://mirrors.tuna.tsinghua.edu.cn/ubuntu|' ubuntu.sources
    grep -n '^URIs' ubuntu.sources
    cd ~
    ```

3. **刷新索引并升级。** `sudo apt update`，看 `Hit`/`Get` 后面是不是镜像站地址；再运行 `sudo apt upgrade`，输入 `y` 升级（第一次可能要几分钟）。
4. **装工具。**

    ```bash
    sudo apt install tree htop tldr nginx
    ```

    读安装前的提示，记下 apt 额外装了哪些依赖包、要下载多少。
5. **试用。**
    - `tree -L 1 /`：用树形显示根目录的第一层；
    - `htop`：看进程，按 `q` 退出；
    - `tldr --update` 下载命令速查库，再运行 `tldr -L zh tar`，看中文的 tar 常用用法（tldr 是社区维护的“命令小抄”，比 man 简短得多）；
    - `curl -I http://localhost`：看到 `HTTP/1.1 200 OK`；WSL 的同学再用 Windows 浏览器打开 `http://localhost`。

第二档 · 改一改：

1. 用 `dpkg -L tldr`、`dpkg -S /usr/bin/htop`、`dpkg -l | grep nginx` 查询，填写记录表。
2. 运行 `sudo apt remove htop`，记下 apt 提醒的“no longer required”的包；再运行 `sudo apt autoremove`，看它们是否被清理。最后把 htop 装回来（第 7 章要用）。
3. 故意把 `ubuntu.sources` 第一个 `URIs:` 改成 `URI:`（用 `sudo vim`），运行 `sudo apt update` 看报错，再用备份恢复。

第三档 · 挑战（选做）：用 `apt-cache depends nginx` 查 nginx 的依赖，和安装时 apt 额外装的包对比：为什么依赖列了 7 个，apt 却只多装了 1 个？用 `apt show nginx-common` 看它是做什么的。

**运行结果（参考）**

```text
xiaoxu@xinghuo:~$ tree -L 1 /
/
├── bin -> usr/bin
├── bin.usr-is-merged
├── boot
├── dev
├── etc
├── home
├── lib -> usr/lib
……
xiaoxu@xinghuo:~$ tldr -L zh tar
tar

归档实用程序。
通常与压缩方法结合使用，例如 gzip 或 bzip2。
更多信息：https://www.gnu.org/software/tar/manual/tar.html。

 - 创建存档并将其写入文件：
   tar cf 目标文件.tar 路径/到/文件1 路径/到/文件2 ...

 - 创建一个 gzip 压缩文件并将其写入文件：
   tar czf 目标文件.tar.gz 路径/到/文件1 路径/到/文件2 ...
……
```

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 换源前后第一个 `URIs` 的值 | |
| 安装 4 个工具时额外装的依赖包 | |
| `dpkg -S /usr/bin/htop` 的结果 | |
| `apt remove htop` 后提示可以清理的包 | |
| 把 `URIs` 改成 `URI` 后的报错 | |
| `curl -I http://localhost` 的第一行 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `sed` 后 `URIs` 没变 | 原来的地址不是 `archive.ubuntu.com`（如 `cn.archive.ubuntu.com` 或云服务商镜像） | 用 `sudo vim` 打开文件，手动把 `URIs:` 后的地址改成镜像站地址 |
| `Could not get lock /var/lib/dpkg/lock-frontend` | 系统在后台自动更新 | 等几分钟再试，不要删锁文件 |
| `tldr tar` 显示 `No tldr entry for tar` | 还没运行 `tldr --update`，或下载失败 | 运行 `tldr --update`；网络不通时换个时间再试 |
| 浏览器打不开 `http://localhost` | Nginx 没在运行，或不是 WSL | `systemctl status nginx`；虚拟机用 IP 地址访问 |

**思考与练习**

1. 为什么换源前要先备份？如果没有备份又改坏了，你还有什么办法恢复？（提示：本节给出了文件的完整内容。）
2. `apt update` 和 `apt upgrade` 哪个会改变已安装的软件？

**实验报告要求**：提交记录表，附 `sudo apt install` 的确认提示截图和浏览器（或 `curl`）访问 Nginx 的截图。

### 实验 6-2 ★ 为 AI 应用准备 Python 环境 { #6-2 }

**实验目的**

1. 理解系统 Python 和虚拟环境的区别，会建、激活、退出虚拟环境；
2. 会给 pip 换国内镜像，用 `requirements.txt` 安装依赖；
3. 能运行随书情感分析应用并用 `curl` 验证。

**实验环境**：Ubuntu 24.04，已完成实验 6-1。

**实验数据**：随书源码 `labs/app/`（复制到 `~/xinghuo/app`）。

**实验步骤**

第一档 · 跑通：

1. **体验保护机制。** 运行 `python3 --version`、`python --version`、`pip install flask`，记下后两个的报错（没装 pip 的话第三条会提示 `command not found`，可以 `sudo apt install python3-pip` 后再试）。
2. **准备代码。** 把随书源码的 `labs/app` 复制成 `~/xinghuo/app`，用 `tree ~/xinghuo/app` 确认有 4 个文件。
3. **建虚拟环境。**

    ```bash
    sudo apt install python3-venv
    cd ~/xinghuo
    python3 -m venv venv
    source venv/bin/activate
    which python pip
    ```

    确认提示符前出现 `(venv)`，`which` 显示的路径在 `~/xinghuo/venv/bin` 下。

4. **pip 换源并装依赖。**

    ```bash
    pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
    cd app
    pip install -r requirements.txt
    pip list
    ```

5. **运行应用。** `python app.py`，看到 `Running on http://127.0.0.1:8000`。**另开一个终端**运行：

    ```bash
    curl localhost:8000/health
    curl -X POST localhost:8000/api/predict -H "Content-Type: application/json" -d '{"text":"这款耳机音质很好，佩戴也舒服"}'
    ```

    WSL 的同学用 Windows 浏览器打开 `http://localhost:8000` 试试网页。回到第一个终端按 `Ctrl+C` 停止，再 `cat app.log` 看日志。

第二档 · 改一改：

1. 自己写 3 句评论（好评、差评各一句，再来一句含“不”的，比如“这次的包装不差”）用 `curl` 测试，记录 `label` 和 `score`。
2. 运行 `deactivate`，再分别运行 `python app.py` 和 `python3 app.py`，记下两个报错；解释为什么，然后重新激活。
3. 运行 `pip freeze`，和 `requirements.txt` 比较：多了哪些行？它们是从哪里来的？

第三档 · 挑战（选做）：在 `~/xinghuo` 下再建一个虚拟环境 `venv2`，激活后只装 `flask==3.0.0`，用 `pip list` 确认 Flask 版本和 `venv` 里的不同；体会“每个项目一个房间、互不影响”。做完后 `deactivate`，`rm -rf ~/xinghuo/venv2` 删除。

**运行结果（参考）**

```text
(venv) xiaoxu@xinghuo:~/xinghuo/app$ curl localhost:8000/health
{"model":"v2","pid":2871,"status":"ok"}
(venv) xiaoxu@xinghuo:~/xinghuo/app$ curl -X POST localhost:8000/api/predict -H "Content-Type: application/json" -d '{"text":"这款耳机音质很好，佩戴也舒服"}'
{"label":"positive","model":"v2","score":3,"text":"这款耳机音质很好，佩戴也舒服"}
```

`pid` 的值每次运行都不一样。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| `python --version` 和 `pip install flask` 的报错 | |
| 激活后 `which python` 的结果 | |
| `pip install -r` 最后一行 | |
| 3 句自写评论的 label 和 score | |
| 不激活时 `python app.py`、`python3 app.py` 的报错及原因 | |
| `pip freeze` 比 requirements.txt 多出的包 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `ensurepip is not available` | 没装 `python3-venv` | 装好后 `rm -rf venv` 重建 |
| `externally-managed-environment` | 没激活虚拟环境 | `source ~/xinghuo/venv/bin/activate` |
| `ModuleNotFoundError: No module named 'flask'` | 没激活，或依赖没装成功 | 激活后再 `pip install -r requirements.txt` |
| `Address already in use`，下一行 `Port 8000 is in use by another program.` | 8000 端口已被占用（比如上一次的程序还在运行） | 找到之前的终端按 `Ctrl+C`；第 7 章学习查找占用端口的进程 |
| `curl: (7) Failed to connect to localhost port 8000 after 0 ms: Couldn't connect to server` | 应用没在运行 | 确认第一个终端里程序还在运行 |
| pip 下载很慢或超时 | 没换源 | 按第 4 步换源，或在命令后加 `-i 镜像地址` |

**思考与练习**

1. 为什么 Ubuntu 24.04 不允许直接用 pip 往系统里装库？
2. 把项目交给别人时，为什么要附上 `requirements.txt` 而不是把整个 `venv` 目录拷给他？

**实验报告要求**：提交记录表，附应用运行时两个终端的截图（或浏览器网页截图）。

### 实验 6-3 ☆ openEuler 上的 dnf 与 iSula { #6-3 }

**实验目的**

1. 会用 `dnf` 和 `rpm` 在 openEuler 上安装、查询、卸载软件；
2. 会安装 iSula，拉取镜像、运行和查看容器（HCIA-openEuler 考点）。

**实验环境**：openEuler 24.03 LTS（虚拟机或 WSL 版，安装方法见附录 B），能上网，当前用户能使用 sudo（或直接用 root）。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：

1. **dnf 基本操作。** 依次运行，注意 dnf 问 `Is this ok [y/N]:` 时要输入 `y`：

    ```bash
    dnf repolist
    dnf search htop
    dnf info tree
    sudo dnf install tree htop
    rpm -qa | grep -E 'tree|htop'
    rpm -ql tree
    rpm -qf /usr/bin/htop
    sudo dnf remove htop
    ```

2. **装 iSula。**

    ```bash
    sudo dnf install iSulad
    sudo systemctl enable --now isulad
    sudo isula version
    ```

3. **运行第一个容器。**

    ```bash
    sudo isula pull openeuler/openeuler:24.03-lts
    sudo isula images
    sudo isula run -it openeuler/openeuler:24.03-lts bash
    ```

    进入容器后运行 `cat /etc/os-release`、`rpm -qa | wc -l`、`hostname`，然后 `exit` 退出。

4. **查看和清理。** `sudo isula ps -a` 找到刚才的容器 ID，`sudo isula rm 容器ID` 删除它。

第二档 · 改一改：

1. 对照 6.4 节的表格，把实验 6-1 第二档的 3 个 dpkg 查询改写成 rpm 命令并运行。
2. 比较容器里 `rpm -qa | wc -l` 的数量和外面系统的数量，说说为什么容器里少那么多。

第三档 · 挑战（选做）：用 `sudo isula run -d --name web openeuler/openeuler:24.03-lts sleep 600` 在后台运行一个容器（`-d` 表示后台），用 `sudo isula ps` 查看，再 `sudo isula exec -it web bash` 进入它，最后 `sudo isula stop web` 和 `sudo isula rm web`。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| `dnf repolist` 列出的仓库 | |
| `rpm -qf /usr/bin/htop` 的结果 | |
| `sudo isula version` 的版本号 | |
| 容器里 `hostname` 的结果 | |
| 容器内、外已安装的 rpm 包数量 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `Error: Failed to download metadata for repo 'OS'` | 网络不通，访问不到软件源 | 检查网络；用 `ping repo.openeuler.org` 测试 |
| 回车后 `Operation aborted.` | dnf 默认答案是 N | 输入 `y` 再回车，或加 `-y` |
| `isula pull` 很慢或失败 | 访问不到镜像仓库 | 按 openEuler 官方文档配置 `registry-mirrors` 镜像加速，重启 isulad |
| isula 命令报错，提示连不上 isulad | isulad 服务没启动 | `sudo systemctl start isulad`，`systemctl status isulad` 查看 |

**思考与练习**

1. 容器和虚拟机都能“在一台电脑里再跑一个系统”，它们有什么不同？（提示：容器和宿主机共用同一个内核。）
2. 什么情况下适合用容器部署应用，什么情况下直接用 apt/dnf 安装就够了？

**实验报告要求**：提交记录表，附 `isula images` 和 `isula ps -a` 的截图。

## 本章小结

- 装软件首选**包管理器**；源码编译、官方脚本、Snap、容器作为补充。
- **软件包**：Debian 系是 `.deb`（`dpkg`/`apt`），Red Hat 系是 `.rpm`（`rpm`/`dnf`，`yum` 是 `dnf` 的旧名）。**依赖**由包管理器自动处理。
- **软件源**就像应用商店。Ubuntu 24.04 的配置在 `/etc/apt/sources.list.d/ubuntu.sources`，换国内**镜像站**就是改 `URIs`；改前备份，改坏了用备份恢复。
- apt：`update` 刷新索引、`upgrade` 升级、`search` 搜索、`show` 看介绍、`install` 安装（`-y` 自动确认）、`remove` 卸载、`purge` 连配置一起删、`autoremove` 清理没人用的自动安装包。安装 `.deb` 文件用 `sudo apt install ./文件.deb`。
- 查询：`dpkg -l` 列出、`dpkg -L` 看包里的文件、`dpkg -S` 查文件属于哪个包；openEuler 对应 `rpm -qa`、`rpm -ql`、`rpm -qf`。
- Python：系统 Python 不要动，不用 `sudo pip`；每个项目一个**虚拟环境**：`python3 -m venv venv` → `source venv/bin/activate` → `pip install -r requirements.txt` → `deactivate`。pip 换源用 `pip config set global.index-url`。
- Nginx：`sudo apt install nginx` 后自动运行，网页目录 `/var/www/html`，配置目录 `/etc/nginx`，`curl -I http://localhost` 验证。
- **容器**把程序和运行环境打包在一起，镜像是模板、容器是实例；openEuler 的 iSula 命令和 Docker 基本相同（`isula pull`、`run`、`ps`、`images`、`rm`）。

```mermaid
mindmap
  root((第 6 章<br/>软件安装))
    安装方式
      包管理器 首选
      源码编译 configure make
      官方脚本 二进制包
      Snap 容器
    软件包
      deb dpkg apt
      rpm rpm dnf
      依赖
    软件源
      ubuntu.sources
      URIs 换镜像
      先备份
    apt
      update upgrade
      search show
      install remove
      purge autoremove
      dpkg -l -L -S
    openEuler
      dnf install remove
      rpm -qa -ql -qf
      yum.repos.d
    Python 环境
      不用 sudo pip
      venv 激活 退出
      pip 换源
      requirements.txt
    Nginx
      var www html
      curl -I
    容器
      镜像 容器
      iSula
```

**下一章预告**

情感分析应用跑起来了，可只要关掉终端，它就停了；Nginx 却一直在后台运行，服务器重启后还会自己启动，这是怎么做到的？下一章学习**进程、服务与定时任务**：用 `ps`、`top` 查看正在运行的程序，结束失控的进程，用 `systemctl` 把情感分析应用做成开机自启的服务，再用 `cron` 让服务器每天凌晨自动备份数据。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref6-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref6-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第 14 章“软件包管理”对照讲解 Debian 系和 Red Hat 系的包管理工具，与 6.3、6.4 节对应。</span>
- <span id="ref6-2"></span>[2] 鸟哥. 鸟哥的 Linux 私房菜：基础学习篇[M]. 4 版. 北京: 人民邮电出版社, 2018.
    <span class="ref-note">第 21、22 章讲源码编译安装和 RPM、YUM 软件管理，适合想深入了解的同学。</span>

**官方文档**

- <span id="ref6-3"></span>[3] Ubuntu. Package management[EB/OL]. [2026-11-01]. <https://documentation.ubuntu.com/server/how-to/software/package-management/>.
    <span class="ref-note">Ubuntu Server 官方文档的软件包管理部分，包括 apt、dpkg 的用法和自动更新，对应 6.3 节。</span>
- <span id="ref6-4"></span>[4] Ubuntu Manpage Repository. sources.list(5)[EB/OL]. [2026-11-01]. <https://manpages.ubuntu.com/manpages/noble/man5/sources.list.5.html>.
    <span class="ref-note">软件源配置文件（含 deb822 格式的 `.sources` 文件）每个字段的权威说明，对应 6.2.1 节。</span>
- <span id="ref6-5"></span>[5] Python Software Foundation. venv — Creation of virtual environments[EB/OL]. [2026-11-01]. <https://docs.python.org/3/library/venv.html>.
    <span class="ref-note">Python 官方文档对虚拟环境的说明，包括激活的原理，对应 6.5.3 节。</span>
- <span id="ref6-6"></span>[6] Python Packaging Authority. Externally Managed Environments[EB/OL]. [2026-11-01]. <https://packaging.python.org/en/latest/specifications/externally-managed-environments/>.
    <span class="ref-note">即 PEP 668 规范，解释为什么发行版禁止 pip 往系统 Python 里装库，对应 6.5.2 节。</span>
- <span id="ref6-7"></span>[7] openEuler 社区. openEuler 24.03 LTS 文档：使用 DNF 管理软件包、iSula 容器引擎[EB/OL]. [2026-11-01]. <https://docs.openeuler.org/zh/>.
    <span class="ref-note">openEuler 官方中文文档，“管理员指南”中的 DNF 一章和“容器”中的 iSulad 一章，对应 6.4 节和 6.8 节。</span>
- <span id="ref6-8"></span>[8] 清华大学 TUNA 协会. Ubuntu 软件仓库镜像使用帮助[EB/OL]. [2026-11-01]. <https://mirrors.tuna.tsinghua.edu.cn/help/ubuntu/>.
    <span class="ref-note">给出不同 Ubuntu 版本（含 24.04 的 deb822 格式）的镜像配置写法，对应 6.2.2 节。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="B" markdown>

**1.** 在 Ubuntu 中，只刷新软件包索引、不安装或升级任何软件的命令是（　　）。

- A. `sudo apt upgrade`
- B. `sudo apt update`
- C. `sudo apt install`
- D. `sudo apt refresh`

</div>

??? tip "答案与解析"
    **答案：B**

    `apt update` 从软件源下载最新的索引；`apt upgrade` 才真正升级已安装的软件。apt 没有 `refresh` 子命令。

    考查：apt update 与 upgrade · 认知层次：记忆 · [回看 6.3.1](#631)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**2.** openEuler 使用的软件包格式和上层包管理工具是（　　）。

- A. `.deb` 和 apt
- B. `.deb` 和 dnf
- C. `.rpm` 和 dnf
- D. `.rpm` 和 apt

</div>

??? tip "答案与解析"
    **答案：C**

    openEuler 属于 Red Hat 家族，用 `.rpm` 包，底层是 `rpm`，上层是 `dnf`（`yum` 是它的旧名，在 openEuler 上指向 dnf）。

    考查：软件包家族 · 认知层次：记忆 · [回看 6.1.2](#612)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**3.** Ubuntu 24.04 的软件源配置文件是（　　）。

- A. `/etc/apt/sources.list.d/ubuntu.sources`
- B. `/etc/yum.repos.d/ubuntu.repo`
- C. `/etc/apt/apt.conf`
- D. `/var/lib/dpkg/status`

</div>

??? tip "答案与解析"
    **答案：A**

    Ubuntu 24.04 改用 deb822 格式，软件源写在 `/etc/apt/sources.list.d/ubuntu.sources`，老的 `/etc/apt/sources.list` 里只剩说明。`/etc/yum.repos.d/` 是 openEuler 等 rpm 系发行版的位置。

    考查：软件源配置 · 认知层次：记忆 · [回看 6.2.1](#621)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**4.** 想知道 `/usr/bin/htop` 这个文件是哪个软件包安装的，应使用（　　）。

- A. `dpkg -l /usr/bin/htop`
- B. `dpkg -L /usr/bin/htop`
- C. `apt show /usr/bin/htop`
- D. `dpkg -S /usr/bin/htop`

</div>

??? tip "答案与解析"
    **答案：D**

    `dpkg -S 文件` 查文件属于哪个包；`dpkg -L 包名` 反过来，查一个包装了哪些文件；`dpkg -l` 列出已安装的包。openEuler 上对应 `rpm -qf`。

    考查：dpkg 查询 · 认知层次：应用 · [回看 6.3.5](#635)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**5.** 运行 `sudo apt remove htop` 后，apt 提示 `libnl-3-200 libnl-genl-3-200` 是 “automatically installed and no longer required”。要清理它们，应运行（　　）。

- A. `sudo apt purge htop`
- B. `sudo apt autoremove`
- C. `sudo apt clean`
- D. `sudo dpkg -r libnl`

</div>

??? tip "答案与解析"
    **答案：B**

    这两个库是当初为了满足 htop 的依赖自动装的，htop 删掉后没人用了，`apt autoremove` 专门清理这类包。`purge` 删的是 htop 本身及其配置文件。

    考查：autoremove · 认知层次：应用 · [回看 6.3.4](#634)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**6.** `sudo apt remove nginx` 与 `sudo apt purge nginx` 的区别是（　　）。

- A. `remove` 需要 sudo，`purge` 不需要
- B. `remove` 只删依赖，`purge` 只删程序
- C. `purge` 会把配置文件一起删除，`remove` 保留配置文件
- D. 两者完全相同

</div>

??? tip "答案与解析"
    **答案：C**

    `remove` 删除程序但保留 `/etc` 下的配置文件，`dpkg -l` 中状态为 `rc`；`purge` 连配置文件一起删掉。

    考查：remove 与 purge · 认知层次：理解 · [回看 6.3.4](#634)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**7.** 在 Ubuntu 24.04 上，没有激活虚拟环境就运行 `pip install flask`，会看到（　　）。

- A. `error: externally-managed-environment`
- B. `Successfully installed flask`
- C. `E: Unable to locate package flask`
- D. `Permission denied`

</div>

??? tip "答案与解析"
    **答案：A**

    Ubuntu 24.04 按 PEP 668 把系统 Python 标记为“外部管理”，禁止 pip 往里面装库，提示用 apt 安装或建虚拟环境。

    考查：系统 Python 保护 · 认知层次：理解 · [回看 6.5.2](#652)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**8.** 已经在 `~/xinghuo` 下用 `python3 -m venv venv` 建好了虚拟环境，激活它的命令是（　　）。

- A. `venv activate`
- B. `python3 venv/bin/activate`
- C. `sudo venv/bin/activate`
- D. `source venv/bin/activate`

</div>

??? tip "答案与解析"
    **答案：D**

    激活要在当前 Shell 里执行 `activate` 脚本，所以用 `source`（也可以写成 `. venv/bin/activate`）。激活后提示符前出现 `(venv)`，退出用 `deactivate`。

    考查：激活虚拟环境 · 认知层次：记忆 · [回看 6.5.3](#653)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**9.** 关于容器，下列说法正确的是（　　）。

- A. 容器就是虚拟机，各自带一个完整的内核
- B. 镜像是模板，容器是镜像运行起来的实例，一个镜像可以运行多个容器
- C. 容器只能在 Windows 上运行
- D. iSula 的命令和 Docker 完全不同

</div>

??? tip "答案与解析"
    **答案：B**

    容器把程序和运行环境打包在一起，与宿主机共用内核，比虚拟机轻；iSula 的命令和 Docker 基本相同，只是把 `docker` 换成 `isula`。

    考查：容器与镜像 · 认知层次：理解 · [回看 6.8.1](#681)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** 下列命令中，需要 `sudo` 才能成功运行的有（　　）。

- A. `apt install tree`
- B. `apt remove htop`
- C. `apt search htop`
- D. `apt upgrade`

</div>

??? tip "答案与解析"
    **答案：ABD**

    安装、卸载、升级会修改系统，要 root 权限；`search`、`show`、`dpkg -l` 这类查询普通用户就能运行。

    考查：apt 与 sudo · 认知层次：理解 · [回看 6.3](#63)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**11.** 关于把 Ubuntu 的软件源换成国内镜像站，下列说法正确的有（　　）。

- A. 镜像站的软件包和官方相同，换源主要是为了下载更快
- B. 换源后不需要运行 `apt update`
- C. 修改前应先备份配置文件
- D. 换源实际上就是修改 `URIs` 一行的地址

</div>

??? tip "答案与解析"
    **答案：ACD**

    镜像站完整复制官方源，签名也一样；改完必须 `sudo apt update` 下载新源的索引。

    考查：换源 · 认知层次：理解 · [回看 6.2.2](#622)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABC" markdown>

**12.** 下列 rpm 命令与功能对应正确的有（　　）。

- A. `rpm -qa`：列出所有已安装的包
- B. `rpm -ql tree`：列出 tree 包安装的文件
- C. `rpm -qf /usr/bin/ls`：查询这个文件属于哪个包
- D. `rpm -e tree`：查看 tree 包的详细信息

</div>

??? tip "答案与解析"
    **答案：ABC**

    `rpm -e` 是卸载（erase）；查看详细信息是 `rpm -qi`。

    考查：rpm 查询 · 认知层次：记忆 · [回看 6.4](#64)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BCD" markdown>

**13.** 关于 Python 虚拟环境，下列说法正确的有（　　）。

- A. 建虚拟环境必须用 sudo
- B. 每个项目可以有自己的虚拟环境，装不同版本的库互不影响
- C. 激活只对当前终端有效，新开的终端要重新激活
- D. 不需要某个虚拟环境时，删除它的目录即可

</div>

??? tip "答案与解析"
    **答案：BCD**

    虚拟环境就是一个普通目录，建在自己家目录下不需要 sudo。

    考查：虚拟环境 · 认知层次：理解 · [回看 6.5.3](#653)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** `sudo apt install ./app.deb` 和 `sudo apt install app.deb` 效果相同。

</div>

??? tip "答案与解析"
    **答案：×**

    带 `./` 时 apt 把它当作本地文件安装；不带路径时会把 `app.deb` 当成软件源里的包名去找，报 `Unable to locate package`。

    考查：安装 .deb 文件 · 认知层次：应用 · [回看 6.3.6](#636)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** 在 openEuler 上，`yum` 命令实际上是指向 `dnf` 的链接，两个名字都能用来安装软件。

</div>

??? tip "答案与解析"
    **答案：√**

    `ls -l /usr/bin/yum` 显示 `yum -> dnf-3`。

    考查：yum 与 dnf · 认知层次：记忆 · [回看 6.4](#64)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** 遇到 `externally-managed-environment` 报错时，加上 `--break-system-packages` 参数重新安装是推荐的做法。

</div>

??? tip "答案与解析"
    **答案：×**

    这个参数会强行往系统 Python 里装库，可能破坏系统工具。正确做法是建虚拟环境。

    考查：系统 Python 保护 · 认知层次：评价 · [回看 6.5.2](#652)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** 用 `apt install` 安装软件时，apt 会自动把缺少的依赖包一起装上。

</div>

??? tip "答案与解析"
    **答案：√**

    安装提示中 `The following additional packages will be installed` 列出的就是自动补上的依赖。用 `dpkg -i` 安装 `.deb` 文件时则不会自动补依赖。

    考查：依赖 · 认知层次：理解 · [回看 6.3.3](#633)
    { .quiz-meta }

**四、简答题**

**18.** 小周说：“我在服务器上 `sudo pip install torch` 装了 PyTorch，方便大家都能用。”请指出这样做的问题，并给出正确的做法。

??? tip "答案与解析"
    **参考答案：** 问题：① Ubuntu 24.04 默认会拒绝（externally-managed-environment），强行安装会往系统 Python 目录里装库，可能和 apt 安装的库冲突，破坏系统工具；② 所有人共用一个版本，有人需要别的版本时就会互相打架；③ 用 root 身份运行来自网络的安装程序，有安全风险。正确做法：每个人（每个项目）在自己的目录下建虚拟环境：`python3 -m venv venv`，`source venv/bin/activate`，再 `pip install torch`；需要统一版本时，把版本写进 `requirements.txt`，大家按清单安装。

    考查：虚拟环境的意义 · 认知层次：评价 · [回看 6.5.2](#652)
    { .quiz-meta }

**19.** 运行 `sudo apt update` 后看到 `E: Malformed entry 1 in sources file /etc/apt/sources.list.d/ubuntu.sources (URI)`。说明这条报错的含义和处理办法。

??? tip "答案与解析"
    **参考答案：** 含义是软件源文件 `ubuntu.sources` 的第 1 段格式不对，问题出在与 URI 有关的字段（比如把 `URIs:` 写成了 `URI:`），apt 读不了软件源，所有 apt 命令都会失败。处理：用改之前的备份恢复：`sudo cp /etc/apt/sources.list.d/ubuntu.sources.bak /etc/apt/sources.list.d/ubuntu.sources`，再 `sudo apt update`；没有备份时，用 `sudo vim` 打开文件，对照 6.2.1 节的正确格式改正字段名。

    考查：软件源故障 · 认知层次：分析 · [回看 6.2.3](#623)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成并写出命令：① 刷新软件索引；② 安装 `tree` 和 `nginx`；③ 查出 `/usr/bin/tree` 属于哪个包；④ 在 `~/demo` 下建虚拟环境 `venv` 并激活，装 `flask==3.1.2`，导出依赖清单到 `requirements.txt`；⑤ 退出虚拟环境，卸载 `tree`。

??? tip "答案与解析"
    **参考做法：** ① `sudo apt update`；② `sudo apt install tree nginx`；③ `dpkg -S /usr/bin/tree`，结果为 `tree: /usr/bin/tree`；④ `mkdir ~/demo && cd ~/demo`，`python3 -m venv venv`（没装 python3-venv 先 `sudo apt install python3-venv`），`source venv/bin/activate`，`pip install flask==3.1.2`，`pip freeze > requirements.txt`；⑤ `deactivate`，`sudo apt remove tree`。

    考查：apt 与虚拟环境综合 · 认知层次：应用 · [回看实验 6-2](#6-2)
    { .quiz-meta }
