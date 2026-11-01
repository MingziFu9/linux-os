---
title: 附录 F openEuler 命令速查
description: Ubuntu 与 openEuler 常用命令和配置的差异对照，供学习 openEuler 和备考 HCIA-openEuler 时速查
---

# 附录 F openEuler 命令速查

本书以 Ubuntu 24.04 为主线，openEuler 24.03 LTS 作对照。两者都是 Linux，**绝大多数命令完全相同**：第 2～4 章的命令行、文件和文本处理，第 7 章的 `systemctl`、`journalctl`、`crontab`，第 8 章的磁盘和 LVM 命令，第 10 章的 Shell 脚本，在两个系统上用法一样。真正不同的集中在软件包、管理员组、网络配置和防火墙几处，汇总在下表。

!!! note "关于本附录的命令"
    `rpm` 查询类命令已在 openEuler 24.03 LTS 官方容器镜像中实际运行；`dnf` 安装、`nmcli`、`firewall-cmd`、iSula 等命令因编者环境无法连接 openEuler 软件源或没有完整的 openEuler 主机，未能实测，写法以 openEuler 官方文档为准。建议想考 HCIA-openEuler 的同学装一台 openEuler 虚拟机，把本表的命令都敲一遍。

## F.1 一眼看出差别

| 项目 | Ubuntu 24.04 | openEuler 24.03 LTS | 本书位置 |
|---|---|---|---|
| 所属家族 | Debian 系 | 独立发展，软件包格式与红帽系相同（rpm） | [第 1 章](../chapters/01-intro/index.md) |
| 软件包格式 | `.deb` | `.rpm` | [第 6 章](../chapters/06-packages/index.md) |
| 包管理命令 | `apt`、`dpkg` | `dnf`（`yum` 是它的别名）、`rpm` | 第 6 章 |
| 软件源配置 | `/etc/apt/sources.list.d/ubuntu.sources` | `/etc/yum.repos.d/openEuler.repo` | 第 6 章 |
| 提示符样式 | `xiaoxu@xinghuo:~$` | `[root@localhost ~]#` | 第 1 章 |
| 安装后默认账号 | 安装时建的普通用户，用 sudo | 常直接使用 root | 第 1、5 章 |
| 管理员组 | `sudo` | `wheel` | [第 5 章](../chapters/05-users/index.md) |
| 密码复杂度 | 较宽松 | 默认检查较严，简单密码提示 `BAD PASSWORD` | 第 5 章 |
| SSH 服务名 | `ssh` | `sshd` | [第 7 章](../chapters/07-processes/index.md)、[第 9 章](../chapters/09-network/index.md) |
| 默认 awk | mawk | gawk（GNU awk） | [第 4 章](../chapters/04-text/index.md) |
| 默认文件系统 | ext4 | xfs | [第 8 章](../chapters/08-storage/index.md) |
| 网络配置 | netplan（YAML 文件） | NetworkManager（`nmcli`、`nmtui`） | 第 9 章 |
| 防火墙 | ufw，默认未启用 | firewalld（`firewall-cmd`），默认已启用 | 第 9 章 |
| 装完软件后的服务 | 一般自动启动并设为开机自启 | 一般要自己 `systemctl enable --now` | 第 7 章 |
| 容器引擎 | Docker（需另装） | iSula（`dnf install iSulad`） | 第 6 章 |
| Python | 3.12，venv 要另装 `python3-venv` | 3.11，venv 已包含在 `python3` 中 | 第 6 章 |

## F.2 软件包管理

| 要做的事 | Ubuntu | openEuler |
|---|---|---|
| 更新软件包索引 | `sudo apt update` | `sudo dnf makecache`（`dnf` 安装时也会自动检查） |
| 安装软件 | `sudo apt install tree` | `sudo dnf install tree`（问 `Is this ok [y/N]:` 时输入 `y`，直接回车等于取消） |
| 卸载软件 | `sudo apt remove tree` | `sudo dnf remove tree` |
| 升级全部软件 | `sudo apt upgrade` | `sudo dnf upgrade` |
| 搜索软件 | `apt search htop` | `dnf search htop` |
| 查看软件详情 | `apt show tree` | `dnf info tree` |
| 查看软件源 | `cat /etc/apt/sources.list.d/ubuntu.sources` | `dnf repolist` |
| 哪个包提供某个命令 | `dpkg -S /usr/bin/tree`（已安装时） | `dnf provides /usr/bin/tree` |
| 列出已安装的包 | `dpkg -l` | `rpm -qa` |
| 某个包是否已安装 | `dpkg -l bash` | `rpm -q bash` |
| 包里有哪些文件 | `dpkg -L bash` | `rpm -ql bash` |
| 文件属于哪个包 | `dpkg -S /bin/bash` | `rpm -qf /bin/bash` |
| 安装本地包文件 | `sudo dpkg -i x.deb` | `sudo rpm -ivh x.rpm`（升级 `-Uvh`，卸载 `rpm -e 包名`） |
| 看操作历史 | `cat /var/log/apt/history.log` | `dnf history` |

## F.3 用户与权限

| 要做的事 | Ubuntu | openEuler |
|---|---|---|
| 新建用户 | `sudo useradd -m -s /bin/bash xiaoli`（或 `adduser`） | `sudo useradd xiaoli`（默认建家目录、用 bash） |
| 授予 sudo 权限 | `sudo usermod -aG sudo xiaoli` | `sudo usermod -aG wheel xiaoli` |
| 其余命令 | `passwd`、`usermod`、`chmod`、`chown`、`umask` 等完全相同 | 同左 |

## F.4 服务、网络与防火墙

| 要做的事 | Ubuntu | openEuler |
|---|---|---|
| 管理 SSH 服务 | `sudo systemctl restart ssh` | `sudo systemctl restart sshd` |
| 查看网络连接 | `ip a`、`networkctl` | `ip a`、`nmcli connection show` |
| 设置固定 IP | 编辑 `/etc/netplan/*.yaml`，`sudo netplan try` | `sudo nmcli connection modify ens3 ipv4.method manual ipv4.addresses 10.0.2.15/24 ipv4.gateway 10.0.2.2 ipv4.dns 10.0.2.3`，再 `sudo nmcli connection up ens3`；或用菜单式的 `nmtui` |
| 防火墙状态 | `sudo ufw status` | `sudo firewall-cmd --state`、`sudo firewall-cmd --list-all` |
| 放行 Web 服务 | `sudo ufw allow 80/tcp` | `sudo firewall-cmd --permanent --add-service=http`，再 `sudo firewall-cmd --reload` |
| 放行某个端口 | `sudo ufw allow 8001/tcp` | `sudo firewall-cmd --permanent --add-port=8001/tcp`，再 `--reload` |
| 删除放行规则 | `sudo ufw delete allow 8001/tcp` | `sudo firewall-cmd --permanent --remove-port=8001/tcp`，再 `--reload` |
| 认证日志 | `/var/log/auth.log` | `/var/log/secure` |
| 系统日志 | `/var/log/syslog`、`journalctl` | `/var/log/messages`、`journalctl` |

!!! warning "firewalld 的 `--permanent` 和 `--reload`"
    不加 `--permanent` 的修改立即生效，但重启后丢失；加了 `--permanent` 的修改要 `--reload` 才生效。所以常见写法是先加 `--permanent`，再 `--reload`。这是 HCIA-openEuler 的常考点。

## F.5 容器引擎 iSula

| 要做的事 | 命令 | Docker 中对应 |
|---|---|---|
| 安装并启动 | `sudo dnf install iSulad`，`sudo systemctl enable --now isulad` | — |
| 查看版本 | `sudo isula version` | `docker version` |
| 下载镜像 | `sudo isula pull openeuler/openeuler:24.03-lts` | `docker pull` |
| 列出镜像 | `sudo isula images` | `docker images` |
| 启动并进入容器 | `sudo isula run -it openeuler/openeuler:24.03-lts bash` | `docker run -it` |
| 列出容器 | `sudo isula ps -a` | `docker ps -a` |
| 停止、删除容器 | `sudo isula stop 容器ID`、`sudo isula rm 容器ID` | `docker stop`、`docker rm` |
| 删除镜像 | `sudo isula rmi 镜像名` | `docker rmi` |
| 镜像加速配置 | `/etc/isulad/daemon.json` 中的 `registry-mirrors` | `/etc/docker/daemon.json` |

## F.6 智能助手

openEuler 提供智能助手 openEuler Intelligence（早期名为 EulerCopilot），可以用中文提问，由它生成命令并解释结果，详见[第 1 章 1.8 节](../chapters/01-intro/index.md#18)。安装和使用方法随版本变化较快，以 openEuler 社区的最新文档为准。

## 参考资料

- openEuler 社区. openEuler 24.03 LTS 文档[EB/OL]. <https://docs.openeuler.org/zh/>.
- 华为人才在线. HCIA-openEuler 认证介绍[EB/OL]. <https://e.huawei.com/cn/talent/>.
