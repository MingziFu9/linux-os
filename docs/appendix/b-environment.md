---
title: 附录 B 实验环境与随书文件
description: WSL2、VirtualBox 虚拟机、openEuler 和云服务器四种实验环境的准备方法，随书文件的获取与清单，以及编者的实测环境
---

# 附录 B 实验环境与随书文件

## B.1 选哪种环境 { #b-1 }

本书的实验在任何一种 Ubuntu 24.04 LTS 环境里都能做。按下表选一种即可，第 1 章已经介绍过它们的区别。

| 环境 | 适合谁 | 优点 | 不足 | 本书哪些实验做不了 |
|---|---|---|---|---|
| **WSL2**（首选） | Windows 10（2004 版及以上）或 Windows 11 的电脑 | 安装最简单，占资源少，和 Windows 互通文件 | 不能练习真实的分区和网卡配置 | 实验 8-2（挂载新磁盘）要改用虚拟机；第 9 章的 netplan 固定 IP 只能看不能改 |
| **VirtualBox 虚拟机** | 苹果电脑（Intel 芯片）、不能用 WSL2 的 Windows 电脑，或想做全部实验的同学 | 一台完整的电脑，可以加硬盘、拍快照，弄坏了一键恢复 | 要下载 3～6 GB 的镜像，至少需要 8 GB 内存的电脑 | 全部能做 |
| **云服务器** | 想体验真实服务器，或电脑配置较低 | 有公网地址，最接近工作场景 | 要注册实名，试用到期后收费 | 实验 8-2 需要在控制台另购一块云硬盘 |
| **网页模拟终端** | 暂时没有 Linux 环境时临时练习 | 打开浏览器就能用 | 只能练第 2～5 章的常用命令 | 大部分实验 |

!!! tip "推荐组合"
    日常学习用 WSL2；做第 8 章磁盘实验和第 9 章网络实验时，再装一台 VirtualBox 虚拟机。想考 HCIA-openEuler 的同学，另装一台 openEuler 虚拟机。

## B.2 WSL2 { #b-2 }

安装步骤见[第 1 章实验 1-1](../chapters/01-intro/index.md#1-1)。下面是装好以后常用的几个操作，都在 Windows 的 PowerShell 里运行（格式示意，具体输出因电脑而异）：

| 要做的事 | PowerShell 中的命令 |
|---|---|
| 查看已安装的发行版和状态 | `wsl -l -v` |
| 关闭所有 WSL（改了 `/etc/wsl.conf` 后要这样重启） | `wsl --shutdown` |
| 更新 WSL | `wsl --update` |
| 把 Ubuntu 整个备份成一个文件 | `wsl --export Ubuntu-24.04 D:\backup\ubuntu.tar` |
| 从备份恢复（装到 D 盘） | `wsl --import Ubuntu2 D:\wsl\ubuntu2 D:\backup\ubuntu.tar` |
| 彻底删除发行版（里面的文件全部丢失） | `wsl --unregister Ubuntu-24.04` |

在 Windows 和 Ubuntu 之间传文件：

- 在 Windows 文件管理器的地址栏输入 `\\wsl$`，可以看到 Ubuntu 的文件，家目录在 `\\wsl$\Ubuntu-24.04\home\你的用户名`；
- 在 Ubuntu 里，Windows 的 C 盘挂载在 `/mnt/c`，例如桌面是 `/mnt/c/Users/你的Windows用户名/Desktop`；
- 在 Ubuntu 里运行 `explorer.exe .`，用 Windows 文件管理器打开当前目录。

!!! warning "实验文件放在 Ubuntu 的家目录里"
    不要把实验目录放在 `/mnt/c` 下：那里的文件权限和 Linux 不同（第 5 章的权限实验会出现奇怪的结果），读写速度也慢得多。

## B.3 VirtualBox 虚拟机安装 Ubuntu { #b-3 }

以下步骤以 VirtualBox 7.x 和 Ubuntu 24.04 LTS 服务器版为例。VirtualBox 的界面随版本略有变化，按钮名称以你安装的版本为准；VirtualBox 下载与使用以其官网（virtualbox.org）文档为准。

**1. 准备**

- 电脑内存 8 GB 以上，硬盘剩余空间 30 GB 以上，BIOS 中已开启虚拟化（Intel VT-x 或 AMD-V）；
- 从 VirtualBox 官网下载安装 VirtualBox；
- 从 Ubuntu 官网或国内镜像站（如 `mirrors.tuna.tsinghua.edu.cn`、`mirrors.aliyun.com` 的 `ubuntu-releases/24.04/` 目录）下载 `ubuntu-24.04.x-live-server-amd64.iso`。服务器版没有图形桌面，占资源少，和真实服务器一样；想要桌面的同学下载 `desktop` 版。

**2. 新建虚拟机**

1. 打开 VirtualBox，点“新建”；名称填 `xinghuo`，ISO 镜像选刚下载的文件，勾选“跳过自动安装”（这样能自己看到每一步）；
2. 内存 4096 MB，处理器 2 个；
3. 新建虚拟硬盘 25 GB（动态分配，用多少占多少）；
4. 点“完成”。

**3. 安装 Ubuntu 服务器版**

启动虚拟机，按安装向导操作，用方向键和回车选择：

1. 语言选 English（服务器版安装界面没有中文，装好以后的命令和本书一样）；
2. 键盘布局默认 English (US)；
3. 安装类型选 Ubuntu Server；
4. 网络默认自动获取（DHCP），直接继续；
5. 代理留空；镜像地址可以改成 `http://mirrors.tuna.tsinghua.edu.cn/ubuntu`（或保持默认，第 6 章再换）；
6. 磁盘选“Use an entire disk”，勾选“Set up this disk as an LVM group”（第 8 章会用到 LVM）；
7. 填写你的名字、服务器名 `xinghuo`、用户名 `xiaoxu`（或你自己的拼音）和密码；
8. **勾选“Install OpenSSH server”**（第 9 章远程登录要用）；
9. 其他软件（snaps）都不选，等待安装完成，选“Reboot Now”。重启时如果提示移除安装介质，直接回车。

**4. 装好以后**

- 用刚才设置的用户名和密码登录（输入密码时屏幕不显示，正常）；
- 先运行 `sudo apt update && sudo apt upgrade -y` 更新系统；
- **拍快照**：在 VirtualBox 主界面选中虚拟机，点“快照”→“生成”，命名为“刚装好”。以后实验弄坏了，选中快照点“恢复”即可；
- 想从 Windows 的终端用 SSH 登录虚拟机：在虚拟机“设置”→“网络”→“端口转发”里添加一条规则，主机端口 2222、子系统端口 22，然后在 Windows 的 PowerShell 里运行 `ssh -p 2222 xiaoxu@127.0.0.1`。

**5. 为实验 8-2 加一块硬盘**

关闭虚拟机，在“设置”→“存储”→“控制器: SATA”上点“添加硬盘”，新建一块 2 GB 的虚拟硬盘。开机后用 `lsblk` 就能看到新的 `sdb`。

## B.4 openEuler 环境 { #b-4 }

想考 HCIA-openEuler 或做实验 1-3、6-3 的同学，可以选下面任一种方式准备 openEuler 24.03 LTS（以 openEuler 官网 `openeuler.org` 的安装指南为准）：

- **WSL 版**：在微软应用商店搜索 openEuler 安装，或在 PowerShell 中运行 `wsl -l -o` 查看可安装的发行版名称后用 `wsl --install -d 名称` 安装；
- **虚拟机**：从 openEuler 官网下载 `openEuler-24.03-LTS-x86_64-dvd.iso`，在 VirtualBox 中新建虚拟机（类型选 Linux，版本选 Other Linux 64-bit 或 Red Hat 64-bit），内存 4 GB、硬盘 25 GB，按图形安装向导完成。安装时记得设置 root 密码，并创建一个普通用户、勾选“将此用户设为管理员”（加入 wheel 组）；
- **云服务器**：华为云 ECS 的公共镜像中可以直接选择 openEuler。

openEuler 与 Ubuntu 的命令差异见[附录 F](f-openeuler.md)。

## B.5 云服务器 { #b-5 }

阿里云、华为云、腾讯云都有面向新用户和学生的免费试用，各家活动经常变化，以官网为准。选购时注意：

1. 镜像选 **Ubuntu 24.04 64 位**（或 openEuler 24.03 LTS）；
2. 配置选最低的 2 核 2 GB 即可完成本书全部实验；
3. 登录方式优先选“密钥对”，下载的私钥文件妥善保存（第 9 章）；
4. **安全组**只放行 22（SSH）和 80（HTTP）端口。云服务器的安全组相当于机房外面的一道防火墙，和服务器里的 ufw 是两层，端口要两处都放行才能访问；
5. 试用到期前记得释放（删除）实例，避免产生费用。

## B.6 获取随书文件 { #b-6 }

随书文件放在本书仓库的 `labs/` 目录里。在 Ubuntu 里运行：

```bash
cd ~
git clone https://github.com/MingziFu9/linux-os.git
cp -r linux-os/labs ~/labs
```

如果提示 `git: command not found`，先 `sudo apt install git`。访问 GitHub 很慢时，可以请老师从课程平台下载 zip 压缩包，复制到 Ubuntu 后用 `unzip linux-os-main.zip` 解压。

| 位置 | 内容 | 使用章节 |
|---|---|---|
| `labs/ch02/make_treasure.sh` | 生成“目录寻宝”用的目录和文件 | 实验 2-1 |
| `labs/ch03/make_messy.sh` | 在家目录生成 15 个乱放的文件 | 第 3 章、实验 3-1 |
| `labs/ch04/access.log` | Nginx 访问日志样例（按固定规则生成，内容为虚构） | 第 4 章、实验 4-2 |
| `labs/ch04/app.conf`、`labs/ch04/conf/` | 用 vim、sed 修改的配置文件 | 实验 4-1、4-3 |
| `labs/ch04/train.log` | 训练日志样例 | 第 4 章 |
| `labs/app/` | 星火评论情感分析小应用（Flask + gunicorn）；模拟训练脚本 `train_sim.py`；捣乱脚本 `hog.sh` | 第 6～10 章 |
| `labs/ch07/xinghuo.service`、`labs/ch07/backup.sh` | systemd 单元文件、备份脚本 | 第 7 章、实验 7-2、7-3 |
| `labs/ch08/make_bloat.sh` | 制造“磁盘被塞满”的现场（约 1.3 GB，做完请清理） | 实验 8-1 |
| `labs/ch09/50-static.yaml`、`labs/ch09/xinghuo.nginx` | netplan 固定 IP 配置、Nginx 站点配置 | 第 9 章、实验 9-1、9-3 |
| `labs/ch10/` | 第 10 章的全部脚本；`deploy/deploy.sh` 是综合项目的一键部署脚本 | 第 10 章 |

## B.7 编者的实测环境 { #b-7 }

书中的运行结果是编者在下面的环境中实际运行得到的。你的输出中用户名、主机名、时间、IP 地址、文件大小、软件的小版本号可能不同，以你的电脑为准。

| 项目 | 版本或说明 |
|---|---|
| 操作系统 | Ubuntu 24.04.5 LTS（服务器版云镜像），内核 6.8.0-147-generic |
| Shell | GNU bash 5.2.21 |
| 主要软件 | vim 9.1、Python 3.12.3、Nginx 1.24.0、OpenSSH 9.6p1、ufw 0.36.2、systemd 255 |
| 示例应用 | Flask 3.1.2、gunicorn 23.0.0 |
| 服务器 | 两台 Ubuntu 24.04 虚拟机：xinghuo（第 7～10 章的“服务器”）和全新安装的 xinghuo-02（第 10 章一键部署） |
| 学生电脑 | 另一台 Ubuntu 24.04 主机 laptop，用于第 9 章从“自己的电脑”远程登录服务器 |
| openEuler | openEuler 24.03 LTS 官方容器镜像（用于 rpm 查询类命令） |
| 地址 | 第 9 章中服务器的“对外地址” `203.0.113.10`、`203.0.113.11` 和学生电脑 `203.0.113.100` 属于专门留给文档示例的地址段（RFC 5737），你的地址以 `ip a` 的结果为准 |

无法实际运行的内容（如 Windows 上的安装界面、openEuler 的 `nmcli` 和 `firewall-cmd`、GPU 服务器上的 `nvidia-smi`）在正文中标注了“格式示意”或“以官方文档为准”。
