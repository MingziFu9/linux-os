---
title: 第 1 章 认识 Linux 与搭建学习环境
description: 了解操作系统做什么、Linux 从哪里来、由哪几层组成、有哪些发行版，并在自己的电脑上用 WSL2 装好 Ubuntu 24.04，敲下第一条命令
---

# 第 1 章 认识 Linux 与搭建学习环境

!!! abstract "本章学时"
    理论 4 学时（线上 3 + 线下 1）· 实验 1 学时（本章共 3 个实验，★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **说出**操作系统的作用，以及 Linux 在服务器、手机、超级计算机和 AI 领域的地位（记忆）；
2. **解释** Linux 的四层体系结构，说清内核和 Shell 各自负责什么（理解）；
3. **区分**内核与发行版，**说出** Debian 和 Red Hat 两大家族的代表发行版和国产操作系统（理解）；
4. **比较** WSL2、虚拟机和云服务器三种上机方式，为自己**选择**合适的一种（评价）；
5. **安装**并登录 Ubuntu 24.04，**读懂**命令提示符，用命令查出系统的基本信息（应用）。

!!! info "先修要求"
    本章是全书第一章，不需要任何 Linux 基础。你需要：

    - 会用 Windows 的开始菜单、文件管理器和浏览器；
    - 能用管理员身份打开 PowerShell（实验 1-1 有步骤）；
    - 一台 Windows 10（2004 版及以上）或 Windows 11 的电脑。苹果电脑和不能用 WSL2 的电脑请看附录 B 的虚拟机路线。

??? abstract "本章概念清单（18 个，点击查看定义和例子）"
    1. [操作系统](../../appendix/glossary.md#g-操作系统)
    2. [开源](../../appendix/glossary.md#g-开源)
    3. [Unix](../../appendix/glossary.md#g-Unix)
    4. [GNU 计划](../../appendix/glossary.md#g-GNU-计划)
    5. [GPL](../../appendix/glossary.md#g-GPL)
    6. [内核](../../appendix/glossary.md#g-内核)
    7. [Shell](../../appendix/glossary.md#g-Shell)
    8. [系统调用](../../appendix/glossary.md#g-系统调用)
    9. [发行版](../../appendix/glossary.md#g-发行版)
    10. [openEuler](../../appendix/glossary.md#g-openEuler)
    11. [LTS](../../appendix/glossary.md#g-LTS)
    12. [WSL](../../appendix/glossary.md#g-WSL)
    13. [虚拟机](../../appendix/glossary.md#g-虚拟机)
    14. [快照](../../appendix/glossary.md#g-快照)
    15. [云服务器](../../appendix/glossary.md#g-云服务器)
    16. [终端](../../appendix/glossary.md#g-终端)
    17. [命令提示符](../../appendix/glossary.md#g-命令提示符)
    18. [root](../../appendix/glossary.md#g-root)

## 情景导入

小许刚到“星火 AI 小组”做实习运维。小组一共四个人，在做一个“评论情感分析”的小应用：用户在网页上输入一句商品评论，程序判断它是好评还是差评。代码已经写得差不多了，接下来要把它放到一台服务器上，让大家随时都能用。

方组长把一张纸条递给小许：“服务器的地址和账号都在上面，系统是 Ubuntu。你先熟悉熟悉。”小许愣住了：他用了十几年电脑，一直用的是 Windows，屏幕上全是图标和窗口；可是组长打开服务器给他看，只有一个黑底白字的窗口，光标在一行奇怪的字后面一闪一闪：

```text
xiaoxu@xinghuo:~$
```

没有桌面，没有鼠标能点的地方。“这就是 Linux？我们的手机、网站、AI 模型都跑在这上面？”

小组里负责运维的老马笑着说：“别怕，Linux 没有你想的那么神秘。先弄清楚三件事：操作系统是干什么的，Linux 和 Windows 有什么不同，然后在你自己的电脑上装一个，天天敲几条命令，一两周就熟了。”

这一章，我们就跟着小许，认识 Linux 的来历和结构，了解各种发行版，然后在自己的电脑上装好 Ubuntu，敲下第一条命令。星火小组的服务器会贯穿全书：到第 10 章，你将亲手把情感分析应用部署上线。

## 1.1 操作系统是什么 { #11 }

### 1.1.1 电脑里的“大管家” { #111 }

一台电脑里有 CPU、内存、硬盘、网卡、显卡、键盘、屏幕……我们平时用的浏览器、微信、Word 这些**应用程序**，并不直接去指挥这些硬件，而是通过一个“中间人”：[**操作系统**](../../appendix/glossary.md#g-操作系统 "管理计算机硬件和软件资源、为应用程序和用户提供服务的系统软件"){ .term }。

可以把电脑想成一家酒店：硬件是房间、厨房、电梯这些设施，应用程序是来住店的客人，操作系统就是酒店的“大管家”。客人想吃饭，不用自己跑进厨房开火，只要告诉前台；前台安排厨师、分配餐桌、记账收钱。几十位客人同时提要求，大管家也能安排得井井有条，不让大家抢成一团。

操作系统主要做三件事：

1. **管硬件**：决定哪个程序什么时候用 CPU、占多少内存、往硬盘的哪个位置写文件；
2. **管程序**：启动程序、让多个程序同时运行、程序出错时把它关掉，不让它拖垮整台电脑；
3. **给人用**：提供图形界面（窗口、图标、鼠标）或命令行界面（输入命令、显示结果），让人能操作电脑。

### 1.1.2 常见的操作系统 { #112 }

你一定用过下面几种操作系统中的几种：

| 操作系统 | 谁在做 | 主要用在哪里 | 是否开源 |
|---|---|---|---|
| Windows | 微软 | 个人电脑、办公 | 否 |
| macOS | 苹果 | 苹果电脑 | 否（底层部分开源） |
| Linux | 全球开源社区和企业 | 服务器、云计算、超级计算机、嵌入式设备 | 是 |
| Android | 谷歌主导 | 手机、平板、电视 | 是（基于 Linux 内核） |
| 鸿蒙（HarmonyOS） | 华为 | 手机、平板、智能家居 | 开源版本 OpenHarmony |

[**开源**](../../appendix/glossary.md#g-开源 "公开程序的源代码，允许任何人在遵守许可证的前提下查看、修改和再发布"){ .term }的意思是把程序的源代码公开，任何人都可以查看、修改和再发布（要遵守许可证的规定，1.2.4 节再讲）。Linux 是开源的，这是它能在全世界流行的重要原因。

### 1.1.3 Linux 在哪里 { #113 }

普通人很少直接看到 Linux，但几乎每天都在用它：

- **手机**：Android 手机的底层是 Linux 内核。
- **网站和 App 的服务器**：你刷的短视频、点的外卖、用的网盘，背后的服务器绝大多数跑 Linux。
- **云计算**：阿里云、华为云、腾讯云上租用的云服务器，默认推荐的系统几乎都是 Linux（第 3 学期的《云计算及应用》会用到）。
- **超级计算机**：全球最快的 500 台超级计算机（TOP500 榜单）从 2017 年 11 月起**全部**运行 Linux。<sup class="cite">[[5]](#ref1-5)</sup>
- **家里的小设备**：无线路由器、智能电视、网络摄像头、汽车的中控屏，很多也是 Linux。
- **人工智能**：训练和运行大模型的 GPU 服务器、学校机房的 A40 服务器，都装着 Linux。

所以，学 AI 绕不开 Linux：后面的《大数据技术处理技术》《机器学习》《神经网络与深度学习》，只要涉及服务器，就要在 Linux 上敲命令。这门课就是为它们打基础的。

## 1.2 Linux 的来历 { #12 }

### 1.2.1 Unix：一切的源头 { #121 }

1969 年，美国贝尔实验室的肯·汤普森（Ken Thompson）和丹尼斯·里奇（Dennis Ritchie）开发了一个小巧的操作系统，后来叫 [**Unix**](../../appendix/glossary.md#g-Unix "1969 年贝尔实验室开发的多用户操作系统，Linux 的设计思想大多来自它"){ .term }。为了让 Unix 能方便地搬到不同的计算机上，里奇还发明了 C 语言，并用 C 重写了 Unix。<sup class="cite">[[3]](#ref1-3)</sup>

Unix 有几个影响深远的设计思想，你在 Linux 里天天都会碰到：

- **一切皆文件**：硬盘、键盘、打印机都被当作文件来访问（第 3 章）；
- **小工具组合**：每个命令只做好一件事，再用“管道”把它们像流水线一样接起来（第 4 章）；
- **多用户**：一台计算机可以同时给很多人用，每个人有自己的账号和权限（第 5 章）。

Unix 后来被许多公司改造成商业版本，价格昂贵，源代码也不再公开。

### 1.2.2 GNU 与自由软件 { #122 }

1983 年，理查德·斯托曼（Richard Stallman）发起 [**GNU 计划**](../../appendix/glossary.md#g-GNU-计划 "1983 年斯托曼发起的自由软件项目，目标是编写一套完全自由的类 Unix 操作系统"){ .term }，目标是写一套完全自由、和 Unix 兼容的操作系统。<sup class="cite">[[6]](#ref1-6)</sup> 到 1990 年左右，GNU 已经写好了编译器、编辑器、命令行工具（我们后面要学的 `ls`、`cp`、`grep` 很多都来自 GNU），唯独缺最核心的一块——**内核**。

### 1.2.3 Linus 和 Linux 内核 { #123 }

1991 年，芬兰赫尔辛基大学 21 岁的学生林纳斯·托瓦兹（Linus Torvalds）想在自己的电脑上用一个类似 Unix 的系统，就自己动手写了一个内核。8 月 25 日，他在网上发帖说：“我在做一个（免费的）操作系统，只是个爱好，不会像 GNU 那样大而专业。”<sup class="cite">[[2]](#ref1-2)</sup> 这个“爱好”就是 **Linux 内核**。

Linus 把代码公开在网上，全世界的程序员开始帮他改进。Linux 内核和 GNU 的工具一拼，一套完整、免费的操作系统就诞生了。所以严格地说，我们用的系统应该叫“GNU/Linux”，平时简称 Linux。

```mermaid
timeline
    title Linux 的来历
    1969 : 贝尔实验室开发 Unix
    1973 : 用 C 语言重写 Unix
    1983 : 斯托曼发起 GNU 计划
    1991 : Linus 发布 Linux 内核
    1993 : Debian 发行版诞生
    2004 : Ubuntu 第一个版本发布
    2019 : 华为开源 openEuler
    2024 : Ubuntu 24.04 LTS 和 openEuler 24.03 LTS 发布
```

### 1.2.4 开源与 GPL { #124 }

Linux 内核采用 [**GPL**](../../appendix/glossary.md#g-GPL "GNU 通用公共许可证，允许自由使用、修改和发布软件，但发布修改版必须同样公开源代码"){ .term }（GNU 通用公共许可证）。用大白话说，GPL 有三个要点：

1. 你可以**免费**使用、复制、修改 Linux；
2. 你可以把改过的版本**发布或出售**；
3. 但如果你发布了改过的版本，就必须**同样公开源代码**，并继续使用 GPL，不能把它变成“闭源”的。

第 3 条像“传帮带”：大家都从开源社区受益，也都要把改进还给社区。正因为这样，今天的 Linux 内核由几千名来自华为、英特尔、谷歌、红帽等公司和社区的开发者共同维护，越来越强大。

!!! tip "开源不等于“没人负责”"
    企业用的 Linux 往往有公司提供付费技术支持，比如红帽公司的 RHEL、Canonical 公司为 Ubuntu 提供的长期维护服务，国内也有麒麟软件、统信软件等公司。开源指的是代码公开，不代表出了问题没人管。

??? microvideo "思维工具微课｜一个学生的业余项目，怎么撑起了全世界的服务器？　4 分 45 秒"

    <video class="mv-video" controls preload="none" playsinline poster="../../assets/video/l1.jpg">
      <source src="../../assets/video/l1.mp4" type="video/mp4">
    </video>

    **这一集的思维工具：权衡表。** 什么时候用：几条路都有道理时。怎么用：列出每条路的得与失。局限：情况变了要重新填。

    **看完选两件做：**

    - 玩一玩：看发行版家族图。
    - 审一审 AI：让它列两种系统的得失。
    - 想一想自己：为一个决定填权衡表。

    <p class="mv-note">本片配音和部分画面由 AI 生成。</p>

## 1.3 Linux 的体系结构 { #13 }

### 1.3.1 四层结构 { #131 }

Linux 系统可以看成一层包一层的“洋葱”，从里到外分为四层：

```mermaid
flowchart TB
    U["用户：在键盘上输入命令"] --> A
    subgraph S [" "]
    A["应用程序：浏览器、Python、Nginx、vim……"] --> SH["Shell：命令解释器（如 bash）"]
    SH --> K["内核（Kernel）：管进程、内存、文件、设备、网络"]
    K --> H["硬件：CPU、内存、硬盘、网卡……"]
    end
```

| 层 | 是什么 | 打个比方 |
|---|---|---|
| 硬件 | CPU、内存、硬盘、网卡等物理设备 | 酒店的房间、厨房、电梯 |
| [**内核**](../../appendix/glossary.md#g-内核 "操作系统最核心的部分，直接管理硬件，为上层程序提供进程、内存、文件、设备和网络等服务"){ .term } | 操作系统的核心，直接管理硬件 | 酒店后台的总经理，只有他能调度所有设施 |
| [**Shell**](../../appendix/glossary.md#g-Shell "用户和内核之间的命令解释器，接收用户输入的命令并交给系统执行，常见的是 bash"){ .term } | 接收你的命令，翻译后交给内核执行 | 前台接待员，听懂客人的话再转告后台 |
| 应用程序 | 各种软件和命令 | 客人用到的各种服务 |

**Linux** 这个词其实有两个意思：狭义上指的是**内核**；广义上指的是“内核 + 各种工具和软件”组成的完整操作系统。1.4 节要讲的“发行版”就是广义的 Linux。

!!! warning "考点"
    “Linux 系统由硬件、内核、Shell、应用程序组成”“Shell 是用户与内核之间的接口（命令解释器）”是常见的选择和判断题。注意：Shell 不是内核的一部分，它是一个普通的程序，可以换（比如把 bash 换成 zsh）。

### 1.3.2 内核管什么 { #132 }

内核是整个系统的“总经理”，主要管五件事：

1. **进程管理**：正在运行的程序叫“进程”。内核决定每个进程什么时候、用多长时间的 CPU，让很多程序看起来在“同时”运行（第 7 章）。
2. **内存管理**：给每个进程分配内存，并保证进程之间互不干扰；内存不够时，把暂时不用的数据挪到硬盘上的交换空间（第 8 章）。
3. **文件系统**：把硬盘上一个个扇区组织成我们看到的目录和文件（第 3、8 章）。
4. **设备驱动**：通过驱动程序和各种硬件打交道，比如键盘、网卡、显卡。AI 服务器里的 NVIDIA 显卡驱动，就是内核里的一个驱动模块。
5. **网络**：实现 TCP/IP 协议，收发网络数据（第 9 章，原理见《计算机网络》）。

应用程序不能直接碰硬件，必须向内核“申请”，这种申请叫[**系统调用**](../../appendix/glossary.md#g-系统调用 "应用程序请求内核提供服务（如读文件、分配内存）的接口"){ .term }。这样设计是为了安全：一个程序写坏了，最多自己崩溃，不会弄坏硬盘或别的程序。

### 1.3.3 一条命令的旅程 { #133 }

你在终端里输入 `ls`，按回车，屏幕上列出了当前目录里的文件。这一瞬间发生了这些事：

1. **你**：在键盘上敲 `l`、`s`、回车。键盘驱动（内核）把按键交给终端窗口。
2. **Shell**（bash）：收到 `ls` 这一行字，明白你要运行一个叫 `ls` 的程序，就到系统里找到 `/usr/bin/ls`，请内核启动它。
3. **应用程序**（ls）：开始运行，向内核发出系统调用：“请把这个目录里有哪些文件告诉我。”
4. **内核**：通过文件系统和磁盘驱动，从硬盘上读出目录信息，交还给 ls。
5. **ls** 把文件名整理好输出；内核把输出交给终端窗口显示出来；ls 运行结束，bash 再次显示提示符，等你输入下一条命令。

下面的动画把这个过程画了出来。点击洋葱的每一层可以看它的作用，点“运行 ls”看请求怎样一层层往里传，结果又怎样一层层传回来。

<iframe class="sim-frame" src="../../sims/linux-layers/main.html" height="520" loading="lazy" title="Linux 体系结构洋葱图"></iframe>

动画：Linux 的四层结构。点击各层看说明；点“运行 ls”“运行 python3”看一条命令从你的键盘出发，经过 Shell、应用程序、内核到达硬件，再把结果送回屏幕的全过程。
{ .sim-caption }

## 1.4 Linux 发行版 { #14 }

### 1.4.1 内核加软件，就是发行版 { #141 }

只有内核还不能用：你还需要 Shell、命令工具、编辑器、安装程序、软件管理工具，可能还要图形桌面。把 Linux 内核和这些软件打包在一起、做成可以直接安装的系统，就叫 [**发行版**](../../appendix/glossary.md#g-发行版 "把 Linux 内核和各种软件、安装程序、软件包管理工具打包在一起、可以直接安装使用的完整操作系统，如 Ubuntu、openEuler"){ .term }（Distribution，简称 distro）。

打个比方：内核是汽车的发动机。同样的发动机，不同的厂家配上不同的车身、座椅、仪表盘，就成了不同品牌、不同风格的车。各个发行版用的都是 Linux 内核，但预装的软件、安装软件的方式、默认设置各不相同。

```text
发行版 = Linux 内核 + GNU 工具 + 软件包管理器 + 安装程序 + 预装软件（+ 图形桌面）
```

### 1.4.2 两大家族 { #142 }

世界上有几百个发行版，但大多数属于两大家族。区分它们最简单的办法，是看它们**怎样安装软件**（第 6 章详讲）：

| 家族 | 软件包格式 | 安装软件的命令 | 代表发行版 |
|---|---|---|---|
| Debian 系 | `.deb` | `apt` | Debian、**Ubuntu**、Linux Mint、deepin、统信 UOS 桌面版 |
| Red Hat 系 | `.rpm` | `dnf`（旧版是 `yum`） | RHEL、Fedora、CentOS Stream、Rocky Linux、AlmaLinux；[**openEuler**](../../appendix/glossary.md#g-openEuler "华为 2019 年开源、现由开放原子开源基金会孵化的服务器操作系统，使用 rpm 包和 dnf 命令"){ .term } 也使用 rpm 和 dnf |

!!! note "CentOS 去哪了？"
    很多老教材和网上的教程用的是 CentOS 7。CentOS 7 已于 2024 年 6 月 30 日停止维护，不再有安全更新，**新装的服务器不要再用**。红帽系的服务器现在多选 Rocky Linux、AlmaLinux，国内则越来越多地选用 openEuler 和基于它的商业发行版。

下面的动画是发行版的“家族树”，点击任意一个发行版，可以看到它的来历、特点和安装软件的命令。

<iframe class="sim-frame" src="../../sims/distro-tree/main.html" height="520" loading="lazy" title="发行版家族树"></iframe>

动画：Linux 发行版家族树。点击一个发行版，看它属于哪个家族、由谁维护、适合做什么、用哪条命令装软件。
{ .sim-caption }

### 1.4.3 国产操作系统 { #143 }

近几年，国产操作系统发展很快，政府、金融、电信、能源等行业的服务器正在大量换用国产系统。它们大多基于 Linux 内核：

- **openEuler（开源欧拉）**：华为 2019 年 12 月开源的服务器操作系统，2021 年捐赠给开放原子开源基金会，由社区共同维护。它支持 x86 和 ARM（如鲲鹏）等多种芯片，每两年发布一个长期支持版本，最新的长期支持版是 **openEuler 24.03 LTS**（2024 年 6 月发布，使用 6.6 版内核）。<sup class="cite">[[8]](#ref1-8)</sup> 本书每章都有“openEuler 怎么做”的小框。
- **银河麒麟、统信 UOS**：两家国内公司（麒麟软件、统信软件）推出的商业操作系统，有桌面版和服务器版，服务器版都推出了基于 openEuler 的版本。
- **openKylin（开放麒麟）**：以桌面为主的国产开源社区发行版。

这些系统的命令和本书讲的基本一样：学会了 Ubuntu，换到 openEuler 或麒麟，只需要记住少数不同的地方（主要是装软件、管防火墙和配网络的命令）。

!!! cert "证书考点 · HCIA-openEuler · openEuler 入门"
    要知道 openEuler 的来历（华为开源、捐赠给开放原子开源基金会）、LTS 版本的发布节奏（两年一个），以及它和 Red Hat 系一样使用 rpm 包和 dnf 命令。详见[证书考点对照](../../certificate.md)。

### 1.4.4 服务器版、桌面版与 LTS { #144 }

同一个发行版，常常分**桌面版**和**服务器版**：

- **桌面版**带图形界面，有窗口、浏览器、办公软件，适合当个人电脑用；
- **服务器版**默认没有图形界面，只有命令行，占用资源少、更稳定，适合 7×24 小时运行。服务器通常放在机房，管理员通过网络远程登录，用命令管理（第 9 章）。

发行版还会分“普通版”和 [**LTS**](../../appendix/glossary.md#g-LTS "长期支持版本，提供多年的安全更新和维护，适合服务器使用"){ .term }（Long Term Support，长期支持）版。以 Ubuntu 为例：

- Ubuntu 每年 4 月和 10 月各发布一个版本，版本号就是年份加月份，比如 24.04 表示 2024 年 4 月；
- 每两年的 4 月发布一个 LTS 版，提供 **5 年**标准安全维护。**Ubuntu 24.04 LTS** 的标准维护到 2029 年 5 月；<sup class="cite">[[7]](#ref1-7)</sup>
- 普通版只维护 9 个月左右，适合尝鲜，不适合服务器。

**服务器一定要选 LTS 版**：服务器一跑就是好几年，换系统很麻烦，需要长期有人发布安全补丁。

### 1.4.5 怎样选择发行版 { #145 }

| 你的情况 | 推荐 | 理由 |
|---|---|---|
| 学习 Linux、做 AI 开发 | **Ubuntu 24.04 LTS** | 资料最多，AI 框架和 GPU 驱动支持最好，WSL 默认就是它 |
| 想考 HCIA-openEuler，或单位用国产服务器 | **openEuler 24.03 LTS** | 国产主流服务器系统，社区活跃 |
| 企业服务器，要和红帽系保持一致 | Rocky Linux / AlmaLinux | 与 RHEL 兼容，免费 |
| 政府、国企的办公电脑 | 统信 UOS、银河麒麟桌面版 | 国产化要求 |

本书以 **Ubuntu 24.04 LTS** 为主线，每章用小框说明 **openEuler 24.03 LTS** 的不同之处。两个系统学会一个，另一个上手很快。

## 1.5 搭建学习环境 { #15 }

学 Linux 最好的办法是天天用。你不用专门买一台电脑，有三种方式可以在现有电脑上用上 Linux。

### 1.5.1 三种方式比一比 { #151 }

| | WSL2（首选） | 虚拟机（VirtualBox） | 云服务器 |
|---|---|---|---|
| 是什么 | Windows 自带的“Linux 子系统”，在 Windows 里直接运行一个真正的 Linux | 在电脑里用软件“模拟”出一台完整的计算机，再在上面装 Linux | 在阿里云、华为云等平台租一台远程服务器 |
| 安装难度 | 一条命令 | 中等：要下载安装镜像、分配内存和硬盘 | 网页上点几下，但要注册实名 |
| 花费 | 免费 | 免费 | 新用户有免费试用，之后按月付费 |
| 占用资源 | 小，开机几秒钟 | 大，要分出 2 GB 以上内存 | 不占本机资源，要联网 |
| 能学到什么 | 本书绝大部分内容 | 全部内容，包括安装系统、分区、加硬盘 | 远程登录、防火墙、对外发布网站 |
| 不太适合 | 第 8 章的分区、挂载新硬盘 | 配置很低的电脑 | 没有网络的场合 |

建议：**平时用 WSL2**，第 8 章需要“加一块硬盘”时可以用虚拟机或随书提供的“文件模拟磁盘”方法，第 9 章想体验真正的远程管理可以领一台免费试用的云服务器。

### 1.5.2 WSL2：Windows 里的 Linux { #152 }

[**WSL**](../../appendix/glossary.md#g-WSL "Windows Subsystem for Linux，Windows 的 Linux 子系统，可以在 Windows 中直接运行 Linux 发行版；WSL2 在轻量虚拟机中运行真正的 Linux 内核"){ .term }（Windows Subsystem for Linux）是微软在 Windows 里提供的“Linux 子系统”。第二代 WSL2 在后台运行一个轻量的虚拟机，里面是**真正的 Linux 内核**，所以绝大多数 Linux 命令和软件都能原样运行。它的好处是：

- 安装简单：管理员 PowerShell 里一条 `wsl --install`，重启后默认装好 Ubuntu；<sup class="cite">[[4]](#ref1-4)</sup>
- 启动快：打开就能用，不用像虚拟机那样等开机；
- 和 Windows 互通：在 Linux 里可以通过 `/mnt/c` 访问 Windows 的 C 盘，在 Windows 文件管理器里也能看到 Linux 的文件。

WSL2 的要求是 **Windows 10 2004 版（内部版本 19041）及以上，或 Windows 11**，并且电脑的 BIOS 里开启了虚拟化（大多数近几年的电脑默认开启）。具体安装步骤见[实验 1-1](#1-1)。

几条常用的 WSL 命令（在 Windows 的 PowerShell 里运行，不是在 Linux 里）：

| 命令 | 作用 |
|---|---|
| `wsl --install` | 安装 WSL 和默认的 Ubuntu |
| `wsl --list --online`（简写 `wsl -l -o`） | 列出可以安装的发行版 |
| `wsl --install -d Ubuntu-24.04` | 安装指定的发行版 |
| `wsl -l -v` | 查看已安装的发行版和它们的 WSL 版本 |
| `wsl` | 进入默认的 Linux |
| `wsl --shutdown` | 关掉所有正在运行的 Linux（相当于关机） |

### 1.5.3 虚拟机：一台“电脑里的电脑” { #153 }

[**虚拟机**](../../appendix/glossary.md#g-虚拟机 "用软件在一台物理计算机上模拟出来的完整计算机，有自己的虚拟 CPU、内存和硬盘，可以安装独立的操作系统"){ .term }软件能在你的电脑里模拟出一台完整的计算机，有虚拟的 CPU、内存、硬盘和网卡，你可以在上面从头安装一个 Linux，就像给一台新电脑装系统一样。免费又好用的虚拟机软件是 **VirtualBox**。

用虚拟机的步骤大致是：

1. 从 Ubuntu 官网或国内镜像站（如清华大学、阿里云的开源镜像站）下载 Ubuntu 24.04 LTS 的安装镜像文件（`.iso`，约 3 GB 到 6 GB）；
2. 在 VirtualBox 里新建一台虚拟机，分配 2 个 CPU、4 GB 内存、25 GB 硬盘；
3. 把镜像文件“插”进虚拟光驱，启动虚拟机，按安装向导装系统。

详细步骤见附录 B。虚拟机的好处是“弄坏了也不怕”：装好以后先拍个[**快照**](../../appendix/glossary.md#g-快照 "把虚拟机某一时刻的完整状态保存下来，以后可以一键恢复到这个状态"){ .term }，以后做实验弄坏了，一键恢复到快照时的样子。

### 1.5.4 云服务器 { #154 }

[**云服务器**](../../appendix/glossary.md#g-云服务器 "云计算平台按需出租的虚拟服务器，用户通过网络远程登录和管理，如阿里云 ECS、华为云 ECS"){ .term }是云计算平台租给你的一台“远程电脑”，放在服务商的机房里，你通过网络登录它。星火小组最终就要把应用部署到这样一台服务器上。阿里云、华为云、腾讯云都有面向新用户和学生的免费试用。领到以后，在网页控制台里点“远程连接”，或者用第 9 章学的 `ssh` 命令登录。

!!! warning "云服务器的安全提醒"
    云服务器有公网地址，全世界都能访问到它。不要设置简单密码，不用的时候及时释放（删除）实例，避免产生费用。第 9 章会讲怎样用密钥登录、开防火墙。

## 1.6 第一次登录 { #16 }

### 1.6.1 终端和提示符 { #161 }

装好 Ubuntu 以后，打开它，你会看到一个黑色（或紫色）的窗口，这就是[**终端**](../../appendix/glossary.md#g-终端 "输入命令、显示结果的文本窗口；终端里运行着 Shell"){ .term }。终端里运行着 Shell 程序，它显示一行字等你输入命令，这行字叫[**命令提示符**](../../appendix/glossary.md#g-命令提示符 "Shell 等待用户输入时显示的一行文字，通常包含用户名、主机名和当前目录"){ .term }：

```text
xiaoxu@xinghuo:~$
```

把它拆开看：

| 部分 | 含义 |
|---|---|
| `xiaoxu` | 当前登录的**用户名** |
| `@` | 分隔符，读作“在” |
| `xinghuo` | 这台计算机的**主机名** |
| `:` | 分隔符 |
| `~` | **当前所在的目录**。`~` 是“家目录”的简写，就是 `/home/xiaoxu`（第 2 章详讲） |
| `$` | 表示当前是**普通用户**；如果是 `#`，表示当前是**超级管理员 root** |

整行读出来就是：“xiaoxu 用户，在 xinghuo 这台机器上，现在位于家目录，可以输入命令了。”

[**root**](../../appendix/glossary.md#g-root "Linux 中权限最高的超级管理员账号，用户 ID 为 0，可以修改系统的任何文件"){ .term }是 Linux 里权限最高的账号，什么都能改，也什么都能删。为了安全，平时用普通用户，需要管理员权限时在命令前面加 `sudo`（第 5 章详讲）。所以看到提示符是 `#` 的时候要格外小心。

!!! note "openEuler 怎么做"
    openEuler 和红帽系的提示符写法不同，用方括号括起来，目录只显示最后一级：

    ```text
    [root@localhost ~]#
    ```

    意思是“root 用户在 localhost 这台机器上，位于家目录”。openEuler 安装时默认创建并使用 root 账号，所以常见的是 `#`。

### 1.6.2 敲下第一条命令 { #162 }

在提示符后面输入命令，按回车执行。先试几条最简单的（`$` 是提示符，不用输入）：

```bash
whoami      # 我是谁：显示当前用户名
hostname    # 这台机器叫什么
date        # 现在的日期和时间
```

编者在 Ubuntu 24.04 上运行的结果：

```text
xiaoxu@xinghuo:~$ whoami
xiaoxu
xiaoxu@xinghuo:~$ hostname
xinghuo
xiaoxu@xinghuo:~$ date
Sun Nov  1 09:53:10 CST 2026
```

`date` 显示的是英文格式：星期日（Sun），11 月（Nov）1 日，9 点 53 分 10 秒，中国标准时间（CST），2026 年。

再查一查这是什么系统：

```bash
cat /etc/os-release   # 显示发行版信息
uname -a              # 显示内核信息
```

```text
xiaoxu@xinghuo:~$ cat /etc/os-release
PRETTY_NAME="Ubuntu 24.04.5 LTS"
NAME="Ubuntu"
VERSION_ID="24.04"
VERSION="24.04.5 LTS (Noble Numbat)"
VERSION_CODENAME=noble
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
SUPPORT_URL="https://help.ubuntu.com/"
BUG_REPORT_URL="https://bugs.launchpad.net/ubuntu/"
PRIVACY_POLICY_URL="https://www.ubuntu.com/legal/terms-and-policies/privacy-policy"
UBUNTU_CODENAME=noble
LOGO=ubuntu-logo
```

`/etc/os-release` 是一个文本文件，`cat` 命令把它的内容显示出来。重点看三行：`PRETTY_NAME` 是完整的系统名称和版本号（24.04.5 表示 24.04 的第 5 次小更新）；`VERSION_CODENAME=noble` 是这一版的代号 Noble Numbat（高贵的袋食蚁兽）；`ID_LIKE=debian` 说明它属于 Debian 家族。

`uname -a` 会输出一长行内核信息，格式类似：

```text
Linux xinghuo 6.6.87.2-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC ... x86_64 x86_64 x86_64 GNU/Linux
```

第一个词 `Linux` 是内核名称，第二个是主机名，第三个是**内核版本号**，最后几项是 CPU 架构（x86_64 表示 64 位英特尔或 AMD 处理器）。内核版本号因安装方式而不同：WSL2 上带 `microsoft-standard-WSL2` 字样，虚拟机或云服务器上的 Ubuntu 24.04 形如 `6.8.0-xx-generic`，openEuler 24.03 形如 `6.6.0-xx.oe2403.x86_64`。

!!! tip "命令敲错了怎么办"
    敲错了不要紧，Linux 会告诉你哪里不对。比如把 `whoami` 敲成 `whoaim`，Ubuntu 会显示：

    ```text
    Command 'whoaim' not found, did you mean:
      command 'whoami' from deb coreutils (9.4-3ubuntu6.2)
    Try: sudo apt install <deb name>
    ```

    第一行说“找不到 whoaim 这个命令，你是不是想输入……”，第二行给出了它猜的正确命令 `whoami`。看清楚拼写，按 ↑ 键调出上一条命令改一改再回车即可。第 2 章会专门讲怎样看懂报错。

### 1.6.3 关机与重启 { #163 }

在服务器上，关机和重启要用命令，而且需要管理员权限：

| 命令 | 作用 |
|---|---|
| `sudo poweroff` | 立即关机 |
| `sudo reboot` | 立即重启 |
| `sudo shutdown -h now` | 立即关机（`-h` 表示 halt，停机） |
| `sudo shutdown -r +10` | 10 分钟后重启（`-r` 表示 reboot），给其他用户留出保存工作的时间 |
| `sudo shutdown -c` | 取消已经安排好的关机或重启 |
| `exit` | 退出当前的终端（不关机） |

!!! warning "服务器不要随便关机"
    你自己的 WSL 或虚拟机可以随便关；但服务器上通常同时有很多人、很多程序在用。关机或重启前，先通知大家，确认没有重要任务在运行。用 `shutdown -r +10` 这种“延时”写法是个好习惯。WSL 的 Ubuntu 一般不用在里面关机：关掉窗口即可，要彻底关闭就在 PowerShell 里运行 `wsl --shutdown`。

## 1.7 本章常见问题对照 { #17 }

| 现象 | 用大白话说 | 怎么查、怎么改 |
|---|---|---|
| PowerShell 里运行 `wsl --install` 提示“请求的操作需要提升” | 没有用管理员身份打开 PowerShell | 在开始菜单里右击 PowerShell，选“以管理员身份运行” |
| 运行 `wsl --install` 只显示一大段帮助文字 | 电脑上已经装过 WSL 的部分组件 | 改用 `wsl --install -d Ubuntu-24.04`；仍不行就运行 `wsl --update` 后再试 |
| 安装时提示需要启用虚拟化 | BIOS 里的虚拟化（Intel VT-x / AMD-V）没有开 | 重启进 BIOS 开启虚拟化；不会操作就改走虚拟机路线或请老师帮忙 |
| 下载卡在 0.0% 不动 | 网络连接微软服务器慢 | 改用 `wsl --install --web-download -d Ubuntu-24.04`，或换个时间、换个网络 |
| 设置密码时屏幕上什么都不显示 | 这是 Linux 的安全设计，输入密码时不显示任何字符 | 照常输入，输完按回车 |
| `Command 'whoaim' not found, did you mean: ...` | 命令拼错了，系统猜你想输入 `whoami` | 核对拼写，Linux 区分大小写，`Whoami` 也不行 |
| 提示符最后是 `#` 而不是 `$` | 当前是 root 管理员 | 小心操作；学习时用普通用户（第 5 章） |

## 1.8 AI 与 Linux：AI 为什么离不开 Linux { #18 }

你可能会问：AI 这么“高大上”，为什么要学一个 30 多年前的操作系统？原因很实在：

1. **AI 服务器几乎都跑 Linux。** 训练大模型要用成百上千块 GPU，这些 GPU 服务器装的都是 Linux。NVIDIA 的显卡驱动、CUDA 计算平台、PyTorch 等深度学习框架，都把 Linux 作为最主要的支持平台，很多功能在 Linux 上最先、最稳定地提供。
2. **超算全是 Linux。** 前面说过，TOP500 超级计算机全部运行 Linux。中国的“神威·太湖之光”等超算也一样。
3. **开源、可定制。** AI 公司可以根据需要修改系统、精简组件，不用付授权费，部署成千上万台服务器也不用担心成本。
4. **命令行适合自动化。** 一个训练任务要跑几天，管理员通过命令和脚本远程启动、监控、出错时自动重试，这些都是 Linux 的强项（第 7、10 章）。

反过来，操作系统也在借助 AI 变得更好用。openEuler 推出了“智能助手”（早期叫 EulerCopilot，新版本叫 openEuler Intelligence）：你可以用中文问它“这台机器的内存还剩多少”“帮我查一下哪个进程最占 CPU”，它会理解你的问题，生成对应的命令并解释结果。<sup class="cite">[[9]](#ref1-9)</sup> 这类“AI 原生”的操作系统功能也是 HCIA-openEuler 认证的考核内容之一。

不过要记住：AI 生成的命令也可能出错，特别是删除文件、修改配置这类命令。**看懂了再执行**，是用 AI 助手的第一条规矩。学好这门课，你才看得懂 AI 给你的命令。

!!! cert "证书考点 · HCIA-openEuler · 面向 AI 时代的操作系统"
    了解 openEuler 在 AI 方面的定位（AI 原生的开源操作系统）和智能助手能做什么：用自然语言查询系统状态、生成和解释命令、辅助运维与调优。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 1-1 | ★ 必做 | 30 分钟 | 用 WSL2 安装 Ubuntu 24.04 |
    | 实验 1-2 | ★ 必做 | 15 分钟 | 认识我的系统：填写“系统身份证” |
    | 实验 1-3 | ☆ 选做 | 20 分钟 | 体验 openEuler，对比两个系统 |

    实验 1-1 的安装过程因电脑而异，书中的屏幕提示是**格式示意**，以你自己电脑上显示的为准；实验 1-2 中 Linux 命令的输出是编者在 Ubuntu 24.04 上实际运行得到的。实验 1-3 可以在网页模拟终端里完成，也可以在 WSL 里装一个真正的 openEuler。

### 实验 1-1 ★ 用 WSL2 安装 Ubuntu 24.04 { #1-1 }

**实验目的**

1. 在自己的 Windows 电脑上用 WSL2 安装 Ubuntu 24.04 LTS；
2. 创建 Linux 用户名和密码，第一次登录 Linux；
3. 会在 Windows 和 Linux 之间来回切换，会关闭 WSL。

**实验环境**：本机 Windows 10（2004 版及以上）或 Windows 11，已联网，硬盘剩余空间 5 GB 以上。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：

1. **查 Windows 版本。** 按 ++win+r++，输入 `winver`，回车。弹出的窗口里，Windows 11 都可以；Windows 10 要看“版本”是否在 2004 及以上（如 21H2、22H2）。
2. **用管理员身份打开 PowerShell。** 点开始菜单，输入 `powershell`，在“Windows PowerShell”上点右键，选“以管理员身份运行”，在弹出的提示里点“是”。
3. **安装 WSL 和 Ubuntu 24.04。** 输入下面的命令，回车：

    ```powershell
    wsl --install -d Ubuntu-24.04
    ```

    屏幕会依次显示正在安装虚拟机平台、WSL、下载 Ubuntu 的进度（格式示意）：

    ```text
    正在安装: 虚拟机平台
    已安装 虚拟机平台。
    正在安装: 适用于 Linux 的 Windows 子系统
    已安装 适用于 Linux 的 Windows 子系统。
    正在安装: Ubuntu 24.04 LTS
    请求的操作成功。直到重新启动系统前更改将不会生效。
    ```

4. **重启电脑。** 重启后，Ubuntu 一般会自动打开一个窗口继续安装；如果没有，从开始菜单里找到“Ubuntu 24.04 LTS”点开。
5. **创建用户。** 第一次启动要等一两分钟解压文件，然后提示你输入用户名和密码（格式示意）：

    ```text
    Installing, this may take a few minutes...
    Please create a default UNIX user account. The username does not need to match your Windows username.
    For more information visit: https://aka.ms/wslusers
    Enter new UNIX username: xiaoxu
    New password:
    Retype new password:
    passwd: password updated successfully
    Installation successful!
    ```

    用户名用**小写英文字母**，比如你名字的拼音；密码输入时屏幕上**不显示任何字符**，这是正常的，输完按回车，再输一遍确认。**一定要记住这个密码**，以后用 `sudo` 时要输入它。

6. **看到提示符就成功了**：

    ```text
    xiaoxu@你的电脑名:~$
    ```

    输入 `whoami` 回车，应该显示你刚才设置的用户名。

第二档 · 改一改：

1. 输入 `exit` 回车，Ubuntu 窗口关闭。打开 PowerShell（不用管理员），输入 `wsl -l -v`，记录显示的发行版名称、状态（Running / Stopped）和版本（应为 2）。
2. 在 PowerShell 里输入 `wsl` 回车，看看提示符变成了什么；再输入 `exit` 回到 PowerShell。
3. 在 Ubuntu 里输入 `ls /mnt/c`，你会看到 Windows C 盘里的文件夹（如 `Users`、`Windows`）。这说明在 Linux 里可以访问 Windows 的文件。

第三档 · 挑战（选做）：在 PowerShell 里运行 `wsl --list --online`，看看还能安装哪些发行版，名单里有没有 openEuler？在 Windows 文件管理器的地址栏输入 `\\wsl$`，回车，看看能不能看到 Ubuntu 里的文件。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| Windows 版本（如 Windows 11 23H2） | |
| 安装用的命令 | |
| Linux 用户名 | |
| `wsl -l -v` 显示的名称、状态、版本 | |
| `ls /mnt/c` 看到的前三个文件夹 | |
| 遇到的问题和解决办法 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| “请求的操作需要提升” | 没用管理员身份打开 PowerShell | 右击 PowerShell，选“以管理员身份运行” |
| 只显示帮助文字，不安装 | 已经装过 WSL 的部分组件 | 运行 `wsl --update`，再运行 `wsl --install -d Ubuntu-24.04` |
| 错误代码 0x80370102 或提示虚拟化未启用 | BIOS 里没开虚拟化 | 进 BIOS 打开 Intel VT-x 或 AMD-V（SVM）；也可改走附录 B 的虚拟机路线 |
| 下载停在 0.0% | 网络问题 | 加 `--web-download` 参数重试 |
| 忘记了 Linux 密码 | — | 在 PowerShell 里用 `wsl -u root` 以 root 身份进入，再运行 `passwd xiaoxu` 重设（xiaoxu 换成你的用户名） |

**思考与练习**

1. WSL2 和虚拟机有什么相同点和不同点？
2. 为什么 Linux 输入密码时不显示星号？这样设计有什么好处？

**实验报告要求**：提交实验记录表，附一张登录成功后执行 `whoami` 的截图。

### 实验 1-2 ★ 认识我的系统：填写“系统身份证” { #1-2 }

**实验目的**

1. 熟悉在提示符后输入命令、按回车执行的操作方式；
2. 会用 `whoami`、`hostname`、`date`、`cat /etc/os-release`、`uname` 查看系统的基本信息；
3. 读懂命令输出中的关键信息。

**实验环境**：实验 1-1 装好的 Ubuntu 24.04（WSL2、虚拟机或云服务器都可以）。没有装好的同学可以先用[网页模拟终端](../../sims/terminal/index.md)。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：依次输入下面的命令，每输入一条按一次回车，观察输出。

```bash
whoami
hostname
date
cat /etc/os-release
uname -s
uname -r
uname -m
```

**运行结果**（编者在 Ubuntu 24.04 上的结果；内核版本号 `uname -r` 一行以你的电脑为准）

```text
xiaoxu@xinghuo:~$ whoami
xiaoxu
xiaoxu@xinghuo:~$ hostname
xinghuo
xiaoxu@xinghuo:~$ date
Sun Nov  1 09:53:10 CST 2026
xiaoxu@xinghuo:~$ cat /etc/os-release
PRETTY_NAME="Ubuntu 24.04.5 LTS"
NAME="Ubuntu"
VERSION_ID="24.04"
VERSION="24.04.5 LTS (Noble Numbat)"
VERSION_CODENAME=noble
ID=ubuntu
ID_LIKE=debian
（后面几行是网址，省略）
xiaoxu@xinghuo:~$ uname -s
Linux
xiaoxu@xinghuo:~$ uname -m
x86_64
```

`uname` 后面跟不同的“选项”，显示的内容不同：`-s` 是内核名称，`-r` 是内核版本号（release），`-m` 是硬件架构（machine），`-a` 是全部（all）。选项是第 2 章的重点。

第二档 · 改一改：

1. 输入 `uname -a`，在长长的一行里找出主机名和内核版本号，看看和单独运行 `hostname`、`uname -r` 的结果是否一致。
2. 输入 `id`，看看输出里除了用户名，还有哪些数字和名字。（提示：`uid` 是用户编号，`groups` 后面是你所在的组，其中应该有 `sudo`，第 5 章会讲它的意思。）
3. 故意输错一条命令，比如 `Whoami`（首字母大写），记下报错信息。

第三档 · 挑战（选做）：输入 `cat /etc/hostname`，和 `hostname` 的结果比较。再输入 `lsb_release -a`，这是另一种查看发行版信息的方法，比较它和 `/etc/os-release` 的内容。

**实验记录表**（系统身份证）

| 项目 | 命令 | 你的结果 |
|---|---|---|
| 用户名 | `whoami` | |
| 主机名 | `hostname` | |
| 当前时间 | `date` | |
| 发行版名称和版本 | `cat /etc/os-release` 的 PRETTY_NAME | |
| 属于哪个家族 | `cat /etc/os-release` 的 ID_LIKE | |
| 内核版本号 | `uname -r` | |
| 硬件架构 | `uname -m` | |
| 用户编号和所在的组 | `id` | |
| `Whoami` 的报错信息 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `cat: /etc/os-release: No such file or directory` | 路径打错，比如漏了 `/` 或写成 `os_release` | 注意是 `/etc/os-release`，中间是减号 |
| `uname: invalid option -- 'R'` | 选项区分大小写 | 用小写 `-r` |
| 命令后面多出一个 `>`，不显示结果 | 输入了不配对的引号 | 按 ++ctrl+c++ 放弃，重新输入 |

**思考与练习**

1. 如果要写一份服务器的“交接文档”，你觉得“系统身份证”里的哪几项最重要？为什么？
2. `whoami` 和 `id` 都能看到用户名，它们有什么区别？

**实验报告要求**：提交填好的“系统身份证”表格和终端截图。

### 实验 1-3 ☆ 体验 openEuler，对比两个系统 { #1-3 }

**实验目的**

1. 登录 openEuler，认识它的提示符和系统信息；
2. 对比 Ubuntu 和 openEuler 的异同，体会“学会一个，另一个上手很快”。

**实验环境**（任选一种）：

- **网页模拟终端**（最简单）：打开[网页模拟终端](../../sims/terminal/index.md)，点“openEuler（实验 1-3）”场景；
- **真实系统**（想考 HCIA-openEuler 的同学推荐）：在微软应用商店搜索 openEuler 安装 WSL 版，或按附录 B 用 VirtualBox 安装 openEuler 24.03 LTS 镜像（从 openEuler 官网下载）。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：在 openEuler 里依次运行实验 1-2 的命令：`whoami`、`hostname`、`cat /etc/os-release`、`uname -r`。

**运行结果**（`cat /etc/os-release` 是编者在 openEuler 24.03 LTS 上实际运行的结果）

```text
[xiaoxu@xinghuo-oe ~]$ cat /etc/os-release
NAME="openEuler"
VERSION="24.03 (LTS)"
ID="openEuler"
VERSION_ID="24.03"
PRETTY_NAME="openEuler 24.03 (LTS)"
ANSI_COLOR="0;31"

```

第二档 · 改一改：把两个系统的结果填进对比表。再在两个系统里各运行一次 `cat /etc/hostname` 和 `ls /`，看看根目录下的文件夹名字是否一样。

第三档 · 挑战（选做）：openEuler 的 `/etc` 目录下还有一个 `openEuler-release` 文件，用 `cat` 看看里面写了什么。

**实验记录表**

| 项目 | Ubuntu 24.04 | openEuler 24.03 |
|---|---|---|
| 提示符长什么样 | | |
| PRETTY_NAME | | |
| ID_LIKE（没有就写“无”） | | |
| 内核版本号 | | |
| `ls /` 的结果是否一样 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| openEuler 里运行 `hostname` 提示 `command not found` | 精简安装（如容器版）没有装这个小工具 | 改用 `cat /etc/hostname`；第 6 章学会装软件后可以用 `dnf install hostname` 补上 |
| 应用商店里找不到 openEuler | 不同地区和版本的商店内容不同 | 改用网页模拟终端或虚拟机路线 |

**思考与练习**：两个系统的内核版本号不一样（Ubuntu 24.04 用 6.8 系列，openEuler 24.03 用 6.6 系列），为什么常用命令却几乎一样？（提示：想一想 1.3 节的四层结构，命令属于哪一层。）

**实验报告要求**：提交对比表，用两三句话总结两个系统的相同点和不同点。

## 本章小结

- **操作系统**是计算机的“大管家”：管硬件、管程序、给人用。Linux 是开源的操作系统，广泛用于服务器、云计算、超级计算机、手机（Android）和 AI 服务器。
- Linux 的来历：1969 年 Unix 诞生；1983 年 GNU 计划开始写自由软件；1991 年 Linus 写出 **Linux 内核**；内核 + GNU 工具组成完整的系统。Linux 内核采用 **GPL** 许可证：可以免费用、改、发布，但发布修改版必须公开源代码。
- Linux 分四层：硬件、**内核**、**Shell**、应用程序。内核管进程、内存、文件、设备和网络；Shell 是用户和内核之间的命令解释器，Ubuntu 默认用 bash。
- **发行版** = 内核 + 工具 + 软件包管理器等。两大家族：Debian 系（`.deb`、`apt`，如 Ubuntu）和 Red Hat 系（`.rpm`、`dnf`，如 Rocky Linux；openEuler 也用 rpm 和 dnf）。国产系统有 openEuler、银河麒麟、统信 UOS 等。服务器要选 **LTS** 版。
- 三种上机方式：**WSL2**（首选，一条命令安装）、**虚拟机**（适合练装系统和分区）、**云服务器**（适合练远程管理）。
- 命令提示符 `用户名@主机名:当前目录$`，`$` 是普通用户，`#` 是 **root**。常用命令：`whoami`、`hostname`、`date`、`cat /etc/os-release`、`uname -a`；关机重启用 `sudo poweroff`、`sudo reboot`、`sudo shutdown`。

```mermaid
mindmap
  root((第 1 章<br/>认识 Linux))
    操作系统
      管硬件
      管程序
      给人用
    Linux 的来历
      Unix 1969
      GNU 1983
      Linux 内核 1991
      开源与 GPL
    四层结构
      硬件
      内核
      Shell
      应用程序
    发行版
      Debian 系 apt
      Red Hat 系 dnf
      国产 openEuler 麒麟 UOS
      LTS 长期支持
    学习环境
      WSL2
      虚拟机
      云服务器
    第一次登录
      提示符 $ 与 #
      whoami hostname date
      os-release uname
      poweroff reboot
```

**下一章预告**

现在你已经有了自己的 Linux，也敲过了几条命令。下一章正式学**命令行**：命令由哪几部分组成，选项和参数是什么，遇到不会的命令怎样自己查帮助；你还会认识 Linux 的目录树，学会用 `pwd`、`cd`、`ls` 在目录之间自由走动——就像小许接到的第一个任务：“到 /var/log 下面看看”。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref1-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref1-1"></span>[1] 鸟哥. 鸟哥的 Linux 私房菜：基础学习篇[M]. 4 版. 北京: 人民邮电出版社, 2018.
    <span class="ref-note">国内流传最广的 Linux 入门书，第 1 章讲 Linux 的历史和发行版，可作为全书的扩展阅读。</span>
- <span id="ref1-2"></span>[2] TORVALDS L, DIAMOND D. Just for Fun: The Story of an Accidental Revolutionary[M]. New York: HarperBusiness, 2001.
    <span class="ref-note">Linus 本人讲述 Linux 诞生经过的自传，1.2.3 节引用的 1991 年发帖经过出自这里。</span>

**经典论文**

- <span id="ref1-3"></span>[3] RITCHIE D M, THOMPSON K. The UNIX Time-Sharing System[J]. Communications of the ACM, 1974, 17(7): 365-375.
    <span class="ref-note">Unix 两位作者介绍 Unix 设计的经典论文，文件系统、进程和 Shell 的思想对应 1.2.1 节和 1.3 节。</span>

**在线资源与数据**

- <span id="ref1-4"></span>[4] Microsoft. How to install Linux on Windows with WSL[EB/OL]. [2026-11-01]. <https://learn.microsoft.com/windows/wsl/install>.
    <span class="ref-note">微软官方的 WSL 安装说明，系统要求和 `wsl --install` 等命令对应 1.5.2 节和实验 1-1。</span>
- <span id="ref1-5"></span>[5] TOP500. Operating System Family / Linux[EB/OL]. [2026-11-01]. <https://www.top500.org/statistics/list/>.
    <span class="ref-note">TOP500 榜单的操作系统统计，可查到从 2017 年 11 月起上榜的 500 台超级计算机全部使用 Linux，对应 1.1.3 节。</span>
- <span id="ref1-6"></span>[6] Free Software Foundation. About the GNU Operating System[EB/OL]. [2026-11-01]. <https://www.gnu.org/gnu/about-gnu.html>.
    <span class="ref-note">GNU 计划的官方介绍，对应 1.2.2 节。</span>
- <span id="ref1-7"></span>[7] Canonical. Ubuntu release cycle[EB/OL]. [2026-11-01]. <https://ubuntu.com/about/release-cycle>.
    <span class="ref-note">Ubuntu 的版本发布节奏和维护期限，24.04 LTS 标准维护到 2029 年 5 月，对应 1.4.4 节。</span>
- <span id="ref1-8"></span>[8] openEuler 社区. openEuler 24.03 LTS: The First AI-Native Open Source Operating System[EB/OL]. (2024-06-12)[2026-11-01]. <https://openeuler.org/en/news/20240612-openEuler%2024.03%20LTS-The%20First%20AI-Native%20Open%20Source%20Operating%20System>.
    <span class="ref-note">openEuler 24.03 LTS 的发布新闻：2024 年 6 月 6 日发布、采用 6.6 内核、两年一个 LTS 版本，对应 1.4.3 节。</span>
- <span id="ref1-9"></span>[9] openEuler 社区. openEuler Intelligence（euler-copilot-framework）[EB/OL]. [2026-11-01]. <https://gitcode.com/openeuler/euler-copilot-framework>.
    <span class="ref-note">openEuler 智能助手的开源代码仓库和说明，对应 1.8 节。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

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

    考查：操作系统的作用 · 认知层次：理解 · [回看 1.1.1](#111)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**2.** Linux 内核最初是由（　　）编写的。

- A. 理查德·斯托曼
- B. 林纳斯·托瓦兹
- C. 丹尼斯·里奇
- D. 比尔·盖茨

</div>

??? tip "答案与解析"
    **答案：B**

    1991 年，芬兰大学生林纳斯·托瓦兹（Linus Torvalds）写出了 Linux 内核。斯托曼发起了 GNU 计划，里奇参与开发了 Unix 并发明了 C 语言。

    考查：Linux 的来历 · 认知层次：记忆 · [回看 1.2.3](#123)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**3.** 在 Linux 中，接收用户输入的命令并交给系统执行的“命令解释器”是（　　）。

- A. 内核
- B. 硬件驱动
- C. 文件系统
- D. Shell

</div>

??? tip "答案与解析"
    **答案：D**

    Shell 位于用户和内核之间，负责解释命令。内核直接管理硬件，不直接和用户打交道。

    考查：Linux 体系结构 · 认知层次：记忆 · [回看 1.3.1](#131)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**4.** 下列发行版中，使用 `apt` 命令安装软件的是（　　）。

- A. Ubuntu
- B. openEuler
- C. Rocky Linux
- D. Fedora

</div>

??? tip "答案与解析"
    **答案：A**

    Ubuntu 属于 Debian 系，用 `.deb` 包和 `apt` 命令。openEuler、Rocky Linux、Fedora 使用 `.rpm` 包和 `dnf` 命令。

    考查：发行版的两大家族 · 认知层次：理解 · [回看 1.4.2](#142)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**5.** 版本号“24.04”表示 Ubuntu 的（　　）。

- A. 第 24 个版本的第 4 次更新
- B. 2004 年 2 月发布
- C. 2024 年 4 月发布
- D. 内核版本是 24.04

</div>

??? tip "答案与解析"
    **答案：C**

    Ubuntu 的版本号是“年份.月份”，24.04 表示 2024 年 4 月发布。它的内核版本是 6.8 系列，和版本号无关。

    考查：Ubuntu 版本号 · 认知层次：理解 · [回看 1.4.4](#144)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**6.** 星火小组要选一个系统装在长期运行的服务器上，最合适的是（　　）。

- A. Ubuntu 25.10
- B. Ubuntu 24.04 LTS
- C. CentOS 7
- D. Windows 11 家庭版

</div>

??? tip "答案与解析"
    **答案：B**

    服务器要选 LTS 版，24.04 LTS 有 5 年标准维护。25.10 是普通版，只维护 9 个月左右；CentOS 7 已于 2024 年 6 月停止维护；Windows 11 家庭版不是服务器系统。

    考查：服务器版与 LTS · 认知层次：应用 · [回看 1.4.4](#144)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**7.** 命令提示符 `xiaoxu@xinghuo:~$` 中，`~` 表示（　　）。

- A. 主机名
- B. 用户名
- C. 根目录
- D. 当前用户的家目录

</div>

??? tip "答案与解析"
    **答案：D**

    `~` 是当前用户家目录的简写，这里就是 `/home/xiaoxu`。`xiaoxu` 是用户名，`xinghuo` 是主机名，根目录写作 `/`。

    考查：命令提示符 · 认知层次：理解 · [回看 1.6.1](#161)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**8.** 要查看当前系统是什么发行版、什么版本，可以使用（　　）。

- A. `cat /etc/os-release`
- B. `whoami`
- C. `date`
- D. `exit`

</div>

??? tip "答案与解析"
    **答案：A**

    `/etc/os-release` 记录了发行版的名称和版本。`whoami` 显示用户名，`date` 显示时间，`exit` 退出终端。

    考查：查看系统信息 · 认知层次：应用 · [回看 1.6.2](#162)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**9.** 要在 10 分钟后重启服务器，正确的命令是（　　）。

- A. `sudo poweroff +10`
- B. `sudo reboot 10`
- C. `sudo shutdown -r +10`
- D. `sudo shutdown -h now`

</div>

??? tip "答案与解析"
    **答案：C**

    `shutdown -r` 表示重启，`+10` 表示 10 分钟后。`shutdown -h now` 是立即关机；A、B 不是正确写法。

    考查：关机与重启 · 认知层次：应用 · [回看 1.6.3](#163)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** Linux 内核负责管理的有（　　）。

- A. 进程
- B. 内存
- C. 用户在网页上填写的表单内容
- D. 设备驱动和网络

</div>

??? tip "答案与解析"
    **答案：ABD**

    内核管进程、内存、文件系统、设备驱动和网络五件事。网页表单内容由浏览器和网站程序处理，不是内核的工作。

    考查：内核的功能 · 认知层次：理解 · [回看 1.3.2](#132)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**11.** 下列属于国产操作系统或国产开源社区发行版的有（　　）。

- A. openEuler
- B. Debian
- C. 统信 UOS
- D. 银河麒麟

</div>

??? tip "答案与解析"
    **答案：ACD**

    openEuler 由华为开源、现由开放原子开源基金会孵化；统信 UOS、银河麒麟是国内公司推出的商业系统。Debian 是国际社区发行版。

    考查：国产操作系统 · 认知层次：记忆 · [回看 1.4.3](#143)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABC" markdown>

**12.** 按照 GPL 许可证，下列做法允许的有（　　）。

- A. 免费下载并使用 Linux
- B. 修改 Linux 的源代码
- C. 把修改后的版本出售，同时公开修改后的源代码
- D. 把修改后的版本出售，但不公开源代码

</div>

??? tip "答案与解析"
    **答案：ABC**

    GPL 允许自由使用、修改、发布和出售，但发布修改版时必须同样公开源代码并继续使用 GPL，所以 D 不允许。

    考查：开源与 GPL · 认知层次：理解 · [回看 1.2.4](#124)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BC" markdown>

**13.** 关于 WSL2，下列说法正确的有（　　）。

- A. WSL2 只能运行少数几条 Linux 命令
- B. WSL2 在轻量虚拟机中运行真正的 Linux 内核
- C. 在 WSL2 的 Linux 里可以通过 `/mnt/c` 访问 Windows 的 C 盘
- D. `wsl --shutdown` 要在 Linux 终端里运行

</div>

??? tip "答案与解析"
    **答案：BC**

    WSL2 运行真正的 Linux 内核，绝大多数命令和软件都能用，A 错。`wsl` 系列命令都在 Windows 的 PowerShell 里运行，D 错。

    考查：WSL2 · 认知层次：理解 · [回看 1.5.2](#152)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="√" markdown>

**14.** Android 手机的底层使用的是 Linux 内核。

</div>

??? tip "答案与解析"
    **答案：√**

    Android 基于 Linux 内核，在上面加了自己的程序框架和应用。

    考查：Linux 的应用领域 · 认知层次：记忆 · [回看 1.1.3](#113)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**15.** Shell 是 Linux 内核的一部分，不能更换。

</div>

??? tip "答案与解析"
    **答案：×**

    Shell 是运行在内核之上的普通程序，Ubuntu 默认用 bash，也可以换成 zsh 等其他 Shell。

    考查：Shell 与内核的关系 · 认知层次：理解 · [回看 1.3.1](#131)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**16.** 提示符最后一个字符是 `#`，说明当前用户是超级管理员 root。

</div>

??? tip "答案与解析"
    **答案：√**

    `$` 表示普通用户，`#` 表示 root。看到 `#` 时操作要格外小心。

    考查：命令提示符 · 认知层次：记忆 · [回看 1.6.1](#161)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**17.** 新建的 Linux 服务器可以继续使用 CentOS 7，因为它非常稳定。

</div>

??? tip "答案与解析"
    **答案：×**

    CentOS 7 已于 2024 年 6 月 30 日停止维护，不再有安全更新，新服务器应选择仍在维护期内的 LTS 发行版，如 Ubuntu 24.04 LTS、openEuler 24.03 LTS、Rocky Linux 9。

    考查：发行版的选择 · 认知层次：评价 · [回看 1.4.2](#142)
    { .quiz-meta }

**四、简答题**

**18.** 用“酒店”的比喻，说明 Linux 四层结构中每一层的作用。

??? tip "答案与解析"
    **参考答案：** 硬件好比酒店的房间、厨房、电梯等设施；内核好比后台的总经理，只有他能直接调度所有设施，负责安排进程、内存、文件、设备和网络；Shell 好比前台接待员，听懂客人（用户）的要求，翻译后转告后台；应用程序好比客人使用的各种服务（浏览器、Python、Nginx 等），它们要用设施时都通过总经理（系统调用）申请，不能自己闯进厨房。

    考查：Linux 体系结构 · 认知层次：理解 · [回看 1.3.1](#131)
    { .quiz-meta }

**19.** 小许的同学有一台 8 GB 内存的 Windows 11 笔记本，想学 Linux，但不想花钱。请帮他比较 WSL2 和虚拟机，给出建议。

??? tip "答案与解析"
    **参考答案：** 两种方式都免费。WSL2 一条命令就能装好，启动只要几秒，占内存少，和 Windows 文件互通，能完成本书绝大部分实验；不足是不太适合练习安装系统、分区和加硬盘。虚拟机要下载几 GB 的镜像、分配 2～4 GB 内存，安装过程长一些，但能体验完整的安装过程，适合练分区、挂载新磁盘，还能拍快照随时恢复。建议他平时用 WSL2；学第 8 章需要加硬盘时，再装一个 VirtualBox 虚拟机，或用随书的“文件模拟磁盘”方法。

    考查：上机方式的比较 · 认知层次：评价 · [回看 1.5.1](#151)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成：① 用命令查出当前用户名、主机名和发行版版本；② 用一条命令查出内核版本号；③ 说出你的提示符中每一部分的含义。

??? tip "答案与解析"
    **参考做法：** ① 依次运行 `whoami`、`hostname`、`cat /etc/os-release`，在 `PRETTY_NAME` 一行读出版本，如 Ubuntu 24.04.5 LTS；② 运行 `uname -r`，WSL2 上的结果带 `microsoft-standard-WSL2`，虚拟机上的 Ubuntu 24.04 形如 `6.8.0-xx-generic`；③ 以 `xiaoxu@xinghuo:~$` 为例：xiaoxu 是用户名，xinghuo 是主机名，`~` 表示当前位于家目录，`$` 表示普通用户。

    考查：查看系统信息 · 认知层次：应用 · [回看实验 1-2](#1-2)
    { .quiz-meta }
