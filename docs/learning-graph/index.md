---
title: 学习图谱
description: 全书核心概念及其先修关系，点一个概念就能看到学习路径
---

# 学习图谱

学习图谱把全书的核心概念和它们之间的“先修关系”画在一张图上：要理解一个概念，得先懂哪些更基础的概念；顺着箭头往回找，就是一条学习路径。

<iframe class="sim-frame" src="main.html" height="900" loading="lazy" title="学习图谱"></iframe>

[全屏打开](main.html){ target=_blank }

## 怎样使用

- **预习**：学新的一章前，点开本章的概念，看看橙色的先修概念自己是否都掌握了，没掌握的先回去复习；
- **复习**：期末复习时，从最后几章的概念出发，顺着学习路径往回梳理，就能把全书串起来；
- **查漏补缺**：做练习时遇到不懂的概念，在搜索框里输入它，看它依赖哪些更基础的概念。

<!-- graph:start -->

图谱共有 **100 个概念、114 条先修关系**，概念按章排列，颜色表示 7 个类别（系统与环境、命令行基础、文件与文本、用户与软件、进程与存储、网络与安全、Shell 脚本）。概念的定义都来自[附录 D 术语表](../appendix/glossary.md)，先修关系由编者根据各章内容整理。

## 文字版

下面按章列出每个概念的直接先修概念，便于打印或用读屏软件阅读。

??? note "第 1 章 认识 Linux（18 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [操作系统](../appendix/glossary.md#g-操作系统) | 系统与环境 | — |
    | [开源](../appendix/glossary.md#g-开源) | 系统与环境 | — |
    | [Unix](../appendix/glossary.md#g-Unix) | 系统与环境 | [操作系统](../appendix/glossary.md#g-操作系统) |
    | [GNU 计划](../appendix/glossary.md#g-GNU-计划) | 系统与环境 | [Unix](../appendix/glossary.md#g-Unix)、[开源](../appendix/glossary.md#g-开源) |
    | [GPL](../appendix/glossary.md#g-GPL) | 系统与环境 | [开源](../appendix/glossary.md#g-开源) |
    | [内核](../appendix/glossary.md#g-内核) | 系统与环境 | [操作系统](../appendix/glossary.md#g-操作系统) |
    | [Shell](../appendix/glossary.md#g-Shell) | 命令行基础 | [内核](../appendix/glossary.md#g-内核) |
    | [系统调用](../appendix/glossary.md#g-系统调用) | 系统与环境 | [内核](../appendix/glossary.md#g-内核) |
    | [发行版](../appendix/glossary.md#g-发行版) | 系统与环境 | [内核](../appendix/glossary.md#g-内核)、[GNU 计划](../appendix/glossary.md#g-GNU-计划) |
    | [openEuler](../appendix/glossary.md#g-openEuler) | 系统与环境 | [发行版](../appendix/glossary.md#g-发行版) |
    | [LTS](../appendix/glossary.md#g-LTS) | 系统与环境 | [发行版](../appendix/glossary.md#g-发行版) |
    | [WSL](../appendix/glossary.md#g-WSL) | 系统与环境 | [发行版](../appendix/glossary.md#g-发行版) |
    | [虚拟机](../appendix/glossary.md#g-虚拟机) | 系统与环境 | [操作系统](../appendix/glossary.md#g-操作系统) |
    | [快照](../appendix/glossary.md#g-快照) | 系统与环境 | [虚拟机](../appendix/glossary.md#g-虚拟机) |
    | [云服务器](../appendix/glossary.md#g-云服务器) | 系统与环境 | [虚拟机](../appendix/glossary.md#g-虚拟机) |
    | [终端](../appendix/glossary.md#g-终端) | 命令行基础 | [Shell](../appendix/glossary.md#g-Shell) |
    | [命令提示符](../appendix/glossary.md#g-命令提示符) | 命令行基础 | [终端](../appendix/glossary.md#g-终端) |
    | [root](../appendix/glossary.md#g-root) | 命令行基础 | [命令提示符](../appendix/glossary.md#g-命令提示符) |

??? note "第 2 章 命令行（17 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [命令行](../appendix/glossary.md#g-命令行) | 命令行基础 | [终端](../appendix/glossary.md#g-终端) |
    | [bash](../appendix/glossary.md#g-bash) | 命令行基础 | [Shell](../appendix/glossary.md#g-Shell) |
    | [选项](../appendix/glossary.md#g-选项) | 命令行基础 | [命令行](../appendix/glossary.md#g-命令行) |
    | [参数](../appendix/glossary.md#g-参数) | 命令行基础 | [命令行](../appendix/glossary.md#g-命令行) |
    | [内置命令](../appendix/glossary.md#g-内置命令) | 命令行基础 | [bash](../appendix/glossary.md#g-bash) |
    | [man 手册](../appendix/glossary.md#g-man-手册) | 命令行基础 | [选项](../appendix/glossary.md#g-选项) |
    | [根目录](../appendix/glossary.md#g-根目录) | 文件与文本 | [命令行](../appendix/glossary.md#g-命令行) |
    | [家目录](../appendix/glossary.md#g-家目录) | 文件与文本 | [根目录](../appendix/glossary.md#g-根目录) |
    | [工作目录](../appendix/glossary.md#g-工作目录) | 文件与文本 | [根目录](../appendix/glossary.md#g-根目录) |
    | [绝对路径](../appendix/glossary.md#g-绝对路径) | 文件与文本 | [根目录](../appendix/glossary.md#g-根目录) |
    | [相对路径](../appendix/glossary.md#g-相对路径) | 文件与文本 | [工作目录](../appendix/glossary.md#g-工作目录) |
    | [隐藏文件](../appendix/glossary.md#g-隐藏文件) | 文件与文本 | [家目录](../appendix/glossary.md#g-家目录) |
    | [Tab 补全](../appendix/glossary.md#g-Tab-补全) | 命令行基础 | [命令行](../appendix/glossary.md#g-命令行) |
    | [命令历史](../appendix/glossary.md#g-命令历史) | 命令行基础 | [bash](../appendix/glossary.md#g-bash) |
    | [别名](../appendix/glossary.md#g-别名) | 命令行基础 | [bash](../appendix/glossary.md#g-bash) |
    | [环境变量](../appendix/glossary.md#g-环境变量) | 命令行基础 | [bash](../appendix/glossary.md#g-bash) |
    | [PATH](../appendix/glossary.md#g-PATH) | 命令行基础 | [环境变量](../appendix/glossary.md#g-环境变量) |

??? note "第 3 章 文件与目录（8 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [FHS](../appendix/glossary.md#g-FHS) | 文件与文本 | [根目录](../appendix/glossary.md#g-根目录) |
    | [一切皆文件](../appendix/glossary.md#g-一切皆文件) | 文件与文本 | [FHS](../appendix/glossary.md#g-FHS) |
    | [通配符](../appendix/glossary.md#g-通配符) | 文件与文本 | [相对路径](../appendix/glossary.md#g-相对路径) |
    | [inode](../appendix/glossary.md#g-inode) | 文件与文本 | [一切皆文件](../appendix/glossary.md#g-一切皆文件) |
    | [硬链接](../appendix/glossary.md#g-硬链接) | 文件与文本 | [inode](../appendix/glossary.md#g-inode) |
    | [软链接](../appendix/glossary.md#g-软链接) | 文件与文本 | [硬链接](../appendix/glossary.md#g-硬链接)、[绝对路径](../appendix/glossary.md#g-绝对路径) |
    | [打包](../appendix/glossary.md#g-打包) | 文件与文本 | [通配符](../appendix/glossary.md#g-通配符) |
    | [压缩](../appendix/glossary.md#g-压缩) | 文件与文本 | [打包](../appendix/glossary.md#g-打包) |

??? note "第 4 章 文本处理（9 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [vim](../appendix/glossary.md#g-vim) | 文件与文本 | [命令行](../appendix/glossary.md#g-命令行) |
    | [标准输入](../appendix/glossary.md#g-标准输入) | 文件与文本 | [命令行](../appendix/glossary.md#g-命令行) |
    | [标准输出](../appendix/glossary.md#g-标准输出) | 文件与文本 | [命令行](../appendix/glossary.md#g-命令行) |
    | [标准错误](../appendix/glossary.md#g-标准错误) | 文件与文本 | [标准输出](../appendix/glossary.md#g-标准输出) |
    | [重定向](../appendix/glossary.md#g-重定向) | 文件与文本 | [标准输出](../appendix/glossary.md#g-标准输出)、[标准错误](../appendix/glossary.md#g-标准错误) |
    | [管道](../appendix/glossary.md#g-管道) | 文件与文本 | [标准输入](../appendix/glossary.md#g-标准输入)、[标准输出](../appendix/glossary.md#g-标准输出) |
    | [正则表达式](../appendix/glossary.md#g-正则表达式) | 文件与文本 | [通配符](../appendix/glossary.md#g-通配符) |
    | [sed](../appendix/glossary.md#g-sed) | 文件与文本 | [正则表达式](../appendix/glossary.md#g-正则表达式) |
    | [awk](../appendix/glossary.md#g-awk) | 文件与文本 | [管道](../appendix/glossary.md#g-管道) |

??? note "第 5 章 用户与权限（8 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [UID](../appendix/glossary.md#g-UID) | 用户与软件 | [root](../appendix/glossary.md#g-root) |
    | [用户组](../appendix/glossary.md#g-用户组) | 用户与软件 | [UID](../appendix/glossary.md#g-UID) |
    | [主组](../appendix/glossary.md#g-主组) | 用户与软件 | [用户组](../appendix/glossary.md#g-用户组) |
    | [附加组](../appendix/glossary.md#g-附加组) | 用户与软件 | [用户组](../appendix/glossary.md#g-用户组) |
    | [sudo](../appendix/glossary.md#g-sudo) | 用户与软件 | [root](../appendix/glossary.md#g-root)、[附加组](../appendix/glossary.md#g-附加组) |
    | [文件权限](../appendix/glossary.md#g-文件权限) | 用户与软件 | [用户组](../appendix/glossary.md#g-用户组) |
    | [umask](../appendix/glossary.md#g-umask) | 用户与软件 | [文件权限](../appendix/glossary.md#g-文件权限) |
    | [特殊权限](../appendix/glossary.md#g-特殊权限) | 用户与软件 | [文件权限](../appendix/glossary.md#g-文件权限) |

??? note "第 6 章 软件与容器（8 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [软件包](../appendix/glossary.md#g-软件包) | 用户与软件 | [发行版](../appendix/glossary.md#g-发行版) |
    | [依赖](../appendix/glossary.md#g-依赖) | 用户与软件 | [软件包](../appendix/glossary.md#g-软件包) |
    | [软件源](../appendix/glossary.md#g-软件源) | 用户与软件 | [软件包](../appendix/glossary.md#g-软件包) |
    | [镜像站](../appendix/glossary.md#g-镜像站) | 用户与软件 | [软件源](../appendix/glossary.md#g-软件源) |
    | [APT](../appendix/glossary.md#g-APT) | 用户与软件 | [依赖](../appendix/glossary.md#g-依赖)、[软件源](../appendix/glossary.md#g-软件源)、[sudo](../appendix/glossary.md#g-sudo) |
    | [DNF](../appendix/glossary.md#g-DNF) | 用户与软件 | [APT](../appendix/glossary.md#g-APT)、[openEuler](../appendix/glossary.md#g-openEuler) |
    | [虚拟环境](../appendix/glossary.md#g-虚拟环境) | 用户与软件 | [APT](../appendix/glossary.md#g-APT) |
    | [容器](../appendix/glossary.md#g-容器) | 用户与软件 | [虚拟环境](../appendix/glossary.md#g-虚拟环境)、[内核](../appendix/glossary.md#g-内核) |

??? note "第 7 章 进程与服务（8 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [进程](../appendix/glossary.md#g-进程) | 进程与存储 | [内核](../appendix/glossary.md#g-内核) |
    | [PID](../appendix/glossary.md#g-PID) | 进程与存储 | [进程](../appendix/glossary.md#g-进程) |
    | [作业](../appendix/glossary.md#g-作业) | 进程与存储 | [进程](../appendix/glossary.md#g-进程) |
    | [信号](../appendix/glossary.md#g-信号) | 进程与存储 | [PID](../appendix/glossary.md#g-PID) |
    | [服务](../appendix/glossary.md#g-服务) | 进程与存储 | [进程](../appendix/glossary.md#g-进程) |
    | [systemd](../appendix/glossary.md#g-systemd) | 进程与存储 | [服务](../appendix/glossary.md#g-服务) |
    | [单元文件](../appendix/glossary.md#g-单元文件) | 进程与存储 | [systemd](../appendix/glossary.md#g-systemd) |
    | [cron](../appendix/glossary.md#g-cron) | 进程与存储 | [服务](../appendix/glossary.md#g-服务) |

??? note "第 8 章 磁盘与监控（8 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [分区](../appendix/glossary.md#g-分区) | 进程与存储 | [一切皆文件](../appendix/glossary.md#g-一切皆文件) |
    | [文件系统](../appendix/glossary.md#g-文件系统) | 进程与存储 | [分区](../appendix/glossary.md#g-分区) |
    | [挂载](../appendix/glossary.md#g-挂载) | 进程与存储 | [文件系统](../appendix/glossary.md#g-文件系统)、[根目录](../appendix/glossary.md#g-根目录) |
    | [fstab](../appendix/glossary.md#g-fstab) | 进程与存储 | [挂载](../appendix/glossary.md#g-挂载) |
    | [LVM](../appendix/glossary.md#g-LVM) | 进程与存储 | [分区](../appendix/glossary.md#g-分区) |
    | [平均负载](../appendix/glossary.md#g-平均负载) | 进程与存储 | [进程](../appendix/glossary.md#g-进程) |
    | [交换空间](../appendix/glossary.md#g-交换空间) | 进程与存储 | [分区](../appendix/glossary.md#g-分区) |
    | [日志轮转](../appendix/glossary.md#g-日志轮转) | 进程与存储 | [cron](../appendix/glossary.md#g-cron) |

??? note "第 9 章 网络与远程（8 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [IP 地址](../appendix/glossary.md#g-IP-地址) | 网络与安全 | — |
    | [网关](../appendix/glossary.md#g-网关) | 网络与安全 | [IP 地址](../appendix/glossary.md#g-IP-地址) |
    | [DNS](../appendix/glossary.md#g-DNS) | 网络与安全 | [IP 地址](../appendix/glossary.md#g-IP-地址) |
    | [端口](../appendix/glossary.md#g-端口) | 网络与安全 | [IP 地址](../appendix/glossary.md#g-IP-地址)、[进程](../appendix/glossary.md#g-进程) |
    | [SSH](../appendix/glossary.md#g-SSH) | 网络与安全 | [端口](../appendix/glossary.md#g-端口)、[服务](../appendix/glossary.md#g-服务) |
    | [密钥对](../appendix/glossary.md#g-密钥对) | 网络与安全 | [SSH](../appendix/glossary.md#g-SSH) |
    | [防火墙](../appendix/glossary.md#g-防火墙) | 网络与安全 | [端口](../appendix/glossary.md#g-端口) |
    | [反向代理](../appendix/glossary.md#g-反向代理) | 网络与安全 | [端口](../appendix/glossary.md#g-端口)、[服务](../appendix/glossary.md#g-服务) |

??? note "第 10 章 Shell 脚本（8 个概念）"

    | 概念 | 类别 | 直接先修 |
    |---|---|---|
    | [Shell 脚本](../appendix/glossary.md#g-Shell-脚本) | Shell 脚本 | [bash](../appendix/glossary.md#g-bash) |
    | [Shebang](../appendix/glossary.md#g-Shebang) | Shell 脚本 | [Shell 脚本](../appendix/glossary.md#g-Shell-脚本) |
    | [变量](../appendix/glossary.md#g-变量) | Shell 脚本 | [Shell 脚本](../appendix/glossary.md#g-Shell-脚本)、[环境变量](../appendix/glossary.md#g-环境变量) |
    | [位置参数](../appendix/glossary.md#g-位置参数) | Shell 脚本 | [变量](../appendix/glossary.md#g-变量)、[参数](../appendix/glossary.md#g-参数) |
    | [退出状态](../appendix/glossary.md#g-退出状态) | Shell 脚本 | [Shell 脚本](../appendix/glossary.md#g-Shell-脚本) |
    | [条件测试](../appendix/glossary.md#g-条件测试) | Shell 脚本 | [退出状态](../appendix/glossary.md#g-退出状态)、[变量](../appendix/glossary.md#g-变量) |
    | [循环](../appendix/glossary.md#g-循环) | Shell 脚本 | [条件测试](../appendix/glossary.md#g-条件测试) |
    | [函数](../appendix/glossary.md#g-函数) | Shell 脚本 | [位置参数](../appendix/glossary.md#g-位置参数) |

<!-- graph:end -->
