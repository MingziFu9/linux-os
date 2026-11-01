---
title: 第 9 章 网络配置与远程管理
description: 用 ip、ping、ss、curl 查看网络和端口，用 hostnamectl、hosts、netplan 配置主机名和固定 IP；用 SSH 远程登录服务器，改成密钥登录并关闭密码登录，用 scp、rsync 传文件；用 ufw 只开放需要的端口，查看登录记录；用 Nginx 反向代理把 AI 应用发布到网上
---

# 第 9 章 网络配置与远程管理

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 实验 1 学时（本章共 3 个实验，★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **说出** IP 地址、网关、DNS、端口的作用，**读懂** `ip addr`、`ip route`、`ss -tlnp` 的输出（理解）；
2. **会用** `ping`、`resolvectl`、`curl` 按“本机、网关、DNS、服务”的顺序排查网络问题（应用）；
3. **会用** `hostnamectl` 改主机名，**会**编辑 `/etc/hosts`，**会写** netplan 配置文件设置固定 IP（应用）；
4. **会用** `ssh` 远程登录，**解释**首次连接时指纹提示的含义；**会**配置密钥登录，关闭密码登录和 root 远程登录（理解、应用）；
5. **会用** `scp`、`rsync` 在电脑和服务器之间传文件（应用）；
6. **会用** ufw 放行、拒绝、删除规则，**解释**规则从上往下匹配的原理；**会**查看登录记录（应用、分析）；
7. **会**配置 Nginx 反向代理，让浏览器通过 80 端口访问 Python 应用（应用）。

!!! info "先修要求"
    学完第 5～7 章：会用 `sudo`、vim（或 nano）改配置文件，会用 `systemctl` 管理服务；第 6 章装好了 Nginx，第 7 章把情感分析应用做成了 `xinghuo` 服务（监听 `127.0.0.1:8000`）。网络原理（IP 分类、子网划分、TCP 三次握手）详见《计算机网络》课程，本章只讲在 Linux 上怎么查、怎么配。

??? abstract "本章概念清单（8 个，点击查看定义和例子）"
    1. [IP 地址](../../appendix/glossary.md#g-IP-地址)
    2. [网关](../../appendix/glossary.md#g-网关)
    3. [DNS](../../appendix/glossary.md#g-DNS)
    4. [端口](../../appendix/glossary.md#g-端口)
    5. [SSH](../../appendix/glossary.md#g-SSH)
    6. [密钥对](../../appendix/glossary.md#g-密钥对)
    7. [防火墙](../../appendix/glossary.md#g-防火墙)
    8. [反向代理](../../appendix/glossary.md#g-反向代理)

## 情景导入

星火小组的服务器一直是在机房里“对着屏幕”操作的。这周学校网络中心发来通知：

> 服务器内网地址固定为 10.0.2.15，网关 10.0.2.2，DNS 10.0.2.3；学校出口已将公网地址 203.0.113.10 的 22、80 端口映射到该服务器。请关闭密码登录，只开放必要端口。

小许看得一头雾水：什么是网关？“映射”又是什么？老马说：“以后你在宿舍、在家里都能连上服务器干活，不用跑机房了。不过服务器一上网，全世界的扫描程序都会来敲门，所以门要锁好：用密钥代替密码，防火墙只开 22 和 80。还有，组里的应用要能让用户在浏览器里直接打开，这事交给 Nginx。”

这一章，小许要学会查看和配置服务器的网络，从自己的电脑远程登录、传文件，把服务器的“门”锁好，最后让情感分析应用正式上线。

!!! note "本章的示例环境"
    书中的服务器 xinghuo 是一台 Ubuntu 24.04 虚拟机，内网地址 10.0.2.15；小许的电脑叫 laptop，地址 203.0.113.100。`203.0.113.x` 是国际上专门留给教材和文档做示例的地址段，不属于任何真实主机。做实验时请换成你自己的服务器地址：用 WSL 的同学可以直接连本机（`localhost`），见实验 9-2。

## 9.1 网络基础：门牌号、大门和电话簿 { #91 }

### 9.1.1 四个概念 { #911 }

把网络想成一座城市，就容易理解了：

| 概念 | 生活比喻 | 星火服务器上的值 |
|---|---|---|
| [**IP 地址**](../../appendix/glossary.md#g-IP-地址 "网络上每台设备的门牌号，常见的 IPv4 地址写成 4 段 0～255 的数字，后面的 /24 表示前 3 段是网络号"){ .term } | 门牌号：每台设备一个，别人靠它找到你 | 10.0.2.15 |
| [**网关**](../../appendix/glossary.md#g-网关 "通往其他网络的出口，发往本网段以外的数据都先交给它转发"){ .term } | 小区大门：要去小区外面，都得从大门出去 | 10.0.2.2 |
| [**DNS**](../../appendix/glossary.md#g-DNS "域名系统，把名字翻译成 IP 地址，像电话簿"){ .term } | 电话簿：查名字得到号码，把 www.ubuntu.com 翻译成 IP | 10.0.2.3 |
| [**端口**](../../appendix/glossary.md#g-端口 "同一台主机上区分不同服务的编号（0～65535），像大楼里的房间号"){ .term } | 房间号：一栋楼（一台主机）里有很多房间（服务） | 22 是 SSH，80 是网页 |

IPv4 地址由 4 段 0～255 的数字组成。地址后面的 `/24` 叫前缀长度，表示前 24 位（前 3 段）是“小区编号”，同一小区（同一网段）的设备可以直接通信，比如 10.0.2.15 和 10.0.2.2 都在 `10.0.2.x` 这个网段。`10.x.x.x`、`172.16～31.x.x`、`192.168.x.x` 是**内网地址**，只在学校、公司、家里内部使用；要让外面访问，需要出口设备做**端口映射**（把公网地址的某个端口转给内网的某台主机）。这就是网络中心通知里说的“映射”。

几个常用端口要记住：

| 端口 | 服务 | 本书在哪里用到 |
|---|---|---|
| 22 | SSH 远程登录 | 9.5 节 |
| 80 | HTTP 网页 | Nginx，第 6 章、9.9 节 |
| 443 | HTTPS 加密网页 | 了解 |
| 53 | DNS | 本机的 systemd-resolved |
| 3306 | MySQL 数据库 | 《数据库基础与应用》 |
| 8000、8888 | 常用于自己开发的应用、Jupyter | 情感分析应用、9.11 节 |

### 9.1.2 `ip addr`：看本机的 IP 地址 { #912 }

`ip` 命令是查看和配置网络的总工具<sup class="cite">[[1]](#ref9-1)</sup>，`ip addr`（可以简写为 `ip a`）列出每块网卡和它的地址：

```text
xiaoxu@xinghuo:~$ ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: ens4: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 52:54:00:12:34:56 brd ff:ff:ff:ff:ff:ff
    inet 10.0.2.15/24 metric 100 brd 10.0.2.255 scope global dynamic ens4
       valid_lft 84317sec preferred_lft 84317sec
    inet6 fec0::5054:ff:fe12:3456/64 scope site dynamic mngtmpaddr noprefixroute 
       valid_lft 86386sec preferred_lft 14386sec
    inet6 fe80::5054:ff:fe12:3456/64 scope link 
       valid_lft forever preferred_lft forever
```

输出很长，抓住三处就够了：

| 位置 | 例子 | 含义 |
|---|---|---|
| 编号和名字 | `2: ens4:` | 网卡名。`lo` 是本机回环（自己连自己，地址永远是 127.0.0.1）；`ens4`、`eth0`、`enp0s3` 是真正的网卡，名字因机器而异 |
| 尖括号里的 `UP` 和 `state UP` | `state UP` | 网卡已启用、网线（虚拟网线）已连通；`DOWN` 表示没连上 |
| `inet` 一行 | `inet 10.0.2.15/24 … dynamic` | IPv4 地址和前缀长度。`dynamic` 表示地址是 DHCP 自动分配的，`valid_lft` 是这次分配的剩余有效时间 |

`inet6` 开头的是 IPv6 地址，`link/ether` 后面是网卡的物理地址（MAC 地址），本课不展开。只想快速看地址，用 `-br`（brief，简洁）：

```text
xiaoxu@xinghuo:~$ ip -br addr
lo               UNKNOWN        127.0.0.1/8 ::1/128 
ens4             UP             10.0.2.15/24 metric 100 fec0::5054:ff:fe12:3456/64 fe80::5054:ff:fe12:3456/64 
```

细心的同学会发现：网络中心说服务器的公网地址是 203.0.113.10，`ip addr` 里却没有它。这是因为公网地址在学校的出口设备上，出口设备再把发往 203.0.113.10 的 22、80 端口转给 10.0.2.15。云服务器也一样，控制台上显示的“公网 IP”通常不会出现在 `ip addr` 里。

!!! tip "旧命令 `ifconfig`"
    很多老教程用 `ifconfig` 看 IP。它属于 net-tools 软件包，Ubuntu 24.04 默认没装，运行会提示 `Command 'ifconfig' not found`。新系统统一用 `ip`，openEuler 也一样。

### 9.1.3 `ip route`：数据从哪个门出去 { #913 }

```text
xiaoxu@xinghuo:~$ ip route
default via 10.0.2.2 dev ens4 proto dhcp src 10.0.2.15 metric 100 
10.0.2.0/24 dev ens4 proto kernel scope link src 10.0.2.15 metric 100 
10.0.2.2 dev ens4 proto dhcp scope link src 10.0.2.15 metric 100 
10.0.2.3 dev ens4 proto dhcp scope link src 10.0.2.15 metric 100 
```

这是服务器的“路线表”，最重要的是第一行：`default via 10.0.2.2` 叫**默认路由**，意思是“去别处的数据，都交给网关 10.0.2.2”。第二行表示去 `10.0.2.x` 本网段的设备不用经过网关，直接从 ens4 发出去。没有 `default` 这一行，服务器就只能和本网段的设备通信，上不了外网。

!!! warning "考点"
    IP 地址、网关、DNS、端口四个概念的作用；`ip addr` 中网卡名、`inet` 地址、`/24` 的含义；`ip route` 中 `default via` 后面是默认网关；常见端口 22、80、443。常考选择题和填空题。

## 9.2 测试网络：一层一层往外查 { #92 }

“上不了网”是最常见的求助。排查时从近到远一层层查，哪一层不通，问题就在哪一层：

| 顺序 | 查什么 | 命令 |
|---|---|---|
| ① | 本机有没有 IP | `ip -br addr` |
| ② | 能不能到网关（出小区大门） | `ping -c 4 网关地址` |
| ③ | DNS 能不能把名字翻译成 IP | `resolvectl query 域名` |
| ④ | 目标服务能不能访问 | `curl -I 网址` |

### 9.2.1 `ping`：喊一声，看有没有回应 { #921 }

`ping` 向对方发一个小数据包，对方收到后回一个，用来测试“通不通”和“有多快”。Linux 的 `ping` 默认会一直发下去，要按 `Ctrl+C` 停止；加 `-c 4` 只发 4 次：

```text
xiaoxu@xinghuo:~$ ping -c 4 10.0.2.2
PING 10.0.2.2 (10.0.2.2) 56(84) bytes of data.
64 bytes from 10.0.2.2: icmp_seq=1 ttl=255 time=1.97 ms
64 bytes from 10.0.2.2: icmp_seq=2 ttl=255 time=0.907 ms
64 bytes from 10.0.2.2: icmp_seq=3 ttl=255 time=0.846 ms
64 bytes from 10.0.2.2: icmp_seq=4 ttl=255 time=1.65 ms

--- 10.0.2.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3009ms
rtt min/avg/max/mdev = 0.846/1.341/1.965/0.478 ms
```

每一行 `64 bytes from` 是一次回应，`time` 是来回用的时间。最后的统计最重要：`4 packets transmitted, 4 received, 0% packet loss` 表示发了 4 个收到 4 个，没有丢包。到网关一般只要几毫秒；丢包率高或时间很长，说明网络质量差。

ping 不通也不一定是网断了。很多云服务器和学校网络为了安全会屏蔽 ping，比如星火服务器 ping 外网的公共 DNS 就收不到回应：

```text
xiaoxu@xinghuo:~$ ping -c 3 -W 2 223.5.5.5
PING 223.5.5.5 (223.5.5.5) 56(84) bytes of data.

--- 223.5.5.5 ping statistics ---
3 packets transmitted, 0 received, 100% packet loss, time 2073ms
```

但它其实能正常上网（下面用 `curl` 验证）。所以 **ping 通说明网络通，ping 不通还要再用 `curl` 确认**。`-W 2` 表示每次最多等 2 秒。

### 9.2.2 DNS：名字翻译成地址 { #922 }

我们记的是 www.ubuntu.com 这样的名字，电脑通信用的是 IP 地址，中间靠 DNS 翻译。查看服务器用的 DNS 服务器，以及让它翻译一个名字：

```text
xiaoxu@xinghuo:~$ resolvectl dns
Global:
Link 2 (ens4): 10.0.2.3
xiaoxu@xinghuo:~$ resolvectl query www.ubuntu.com
www.ubuntu.com: 185.125.190.29                              -- link: ens4
                185.125.190.20                              -- link: ens4
                185.125.190.21                              -- link: ens4
```

一个名字可以对应好几个 IP 地址（大网站用多台服务器分担访问）。也可以用 `nslookup www.ubuntu.com`，很多教程和考试用它，效果相同。

Ubuntu 用 systemd-resolved 服务管 DNS。如果你打开 `/etc/resolv.conf`，会看到 `nameserver 127.0.0.53`：这是本机的 DNS 中转站，真正的 DNS 服务器要用 `resolvectl dns` 看。文件开头写着 `Do not edit`，**不要直接改它**，改 DNS 用 9.4.3 节的 netplan。

名字翻译不出来时，会看到这样的报错：

```text
xiaoxu@xinghuo:~$ ping -c 3 www.example-not-exist.cn
ping: www.example-not-exist.cn: Name or service not known
```

`Name or service not known` 的意思是“查不到这个名字”：可能是名字打错了，也可能是 DNS 服务器不通。

### 9.2.3 `curl`：直接访问服务 { #923 }

第 6 章用过 `curl -I` 看网页的响应头。它是测试网页服务最直接的方法：

```text
xiaoxu@xinghuo:~$ curl -I http://www.ubuntu.com
HTTP/1.1 301 Moved Permanently
content-length: 0
location: https://www.ubuntu.com/
date: Sun, 01 Nov 2026 07:17:39 GMT
```

能收到 `HTTP/1.1` 开头的响应，就说明从服务器到对方网站的整条路是通的（`301` 是“搬家了，请去 https 地址”，也是正常回应）。连不上时，`curl` 的报错能告诉你卡在哪一步：

| 报错 | 意思 | 卡在哪一层 |
|---|---|---|
| `curl: (6) Could not resolve host: …` | 名字翻译不出来 | DNS（③） |
| `curl: (7) Failed to connect to … Couldn't connect to server` | 对方明确拒绝：那个端口没有程序在监听 | 服务（④）：服务没启动或端口写错 |
| `curl: (28) Failed to connect to … after 135033 ms: Couldn't connect to server` | 等了两分多钟没有任何回应 | 中间被防火墙拦了，或地址根本不存在 |

后两种的区别要记住：**马上被拒绝，说明能到达对方但门没开；一直等到超时，说明路上被拦住了**。9.7 节配防火墙时会看到第三种情况。

## 9.3 谁在占用哪个端口：`ss` { #93 }

第 7 章启动应用时遇到过 `Address already in use`（端口被占用）。查端口用 `ss`（socket statistics），最常用的组合是 `-tlnp`：

| 选项 | 含义 |
|---|---|
| `-t` | 只看 TCP（网页、SSH 都是 TCP） |
| `-l` | 只看正在监听（listen，等别人来连）的端口 |
| `-n` | 端口显示成数字（22），不翻译成名字（ssh） |
| `-p` | 显示是哪个进程（要 `sudo` 才能看到别人的进程） |

```text
xiaoxu@xinghuo:~$ sudo ss -tlnp
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      2048       127.0.0.1:8000      0.0.0.0:*    users:(("gunicorn",pid=2750,fd=5),("gunicorn",pid=2749,fd=5),("gunicorn",pid=2746,fd=5))
LISTEN 0      4096      127.0.0.54:53        0.0.0.0:*    users:(("systemd-resolve",pid=638,fd=17))
LISTEN 0      4096   127.0.0.53%lo:53        0.0.0.0:*    users:(("systemd-resolve",pid=638,fd=15))
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=2300,fd=5),("nginx",pid=2299,fd=5),("nginx",pid=2298,fd=5),("nginx",pid=2297,fd=5),("nginx",pid=2294,fd=5))
LISTEN 0      4096         0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=2945,fd=3),("systemd",pid=1,fd=126))
LISTEN 0      511             [::]:80           [::]:*    users:(("nginx",pid=2300,fd=6),("nginx",pid=2299,fd=6),("nginx",pid=2298,fd=6),("nginx",pid=2297,fd=6),("nginx",pid=2294,fd=6))
LISTEN 0      4096            [::]:22           [::]:*    users:(("sshd",pid=2945,fd=4),("systemd",pid=1,fd=127))
```

重点看 `Local Address:Port` 和 `Process` 两列：

- `0.0.0.0:22`，进程 sshd：SSH 服务在 22 端口等待连接；
- `0.0.0.0:80`，进程 nginx：Nginx 在 80 端口；
- `127.0.0.1:8000`，进程 gunicorn：第 7 章的情感分析应用在 8000 端口；
- `[::]:80`、`[::]:22`：同样的服务在 IPv6 上监听。

**地址部分决定了谁能连进来**，这一点非常重要：

| 监听地址 | 含义 | 比喻 |
|---|---|---|
| `0.0.0.0`（或 `*`、`[::]`） | 本机所有网卡都接受连接，外面的电脑能连 | 大门朝街开 |
| `127.0.0.1` | 只接受本机自己的连接，外面连不上 | 只开内门，只有屋里的人能进 |

情感分析应用故意只监听 `127.0.0.1:8000`，外面不能直接访问，必须经过 Nginx（9.9 节）。这样应用不直接暴露在网上，更安全。

想知道某个端口被谁占了，接 `grep`：`sudo ss -tlnp | grep :80`。不加 `-p` 时不需要 `sudo`，但看不到进程名。

!!! warning "考点"
    `ss -tlnp` 各选项的含义，从输出中读出某端口由哪个进程监听；`0.0.0.0` 和 `127.0.0.1` 监听的区别。也可能考旧命令 `netstat -tlnp`（net-tools 软件包，用法相同）。

## 9.4 配置网络 { #94 }

### 9.4.1 主机名：`hostnamectl` { #941 }

主机名就是提示符 `xiaoxu@xinghuo` 里 `@` 后面的部分。查看和修改：

```text
xiaoxu@xinghuo:~$ hostnamectl
 Static hostname: xinghuo
       Icon name: computer-vm
         Chassis: vm 🖴
      Machine ID: 1f92d71531e54551b2ba0ba6f1417252
         Boot ID: 6b22a6daf0b244aeafbd2a16ff94db17
  Virtualization: qemu
Operating System: Ubuntu 24.04.5 LTS
          Kernel: Linux 6.8.0-147-generic
    Architecture: x86-64
 Hardware Vendor: QEMU
  Hardware Model: Standard PC _Q35 + ICH9, 2009_
Firmware Version: 1.16.3-debian-1.16.3-2
   Firmware Date: Tue 2014-04-01
    Firmware Age: 12y 7month 1d
xiaoxu@xinghuo:~$ sudo hostnamectl set-hostname xinghuo-test
xiaoxu@xinghuo:~$ hostname
xinghuo-test
```

`hostnamectl` 还顺便显示了系统版本、内核版本和是不是虚拟机（`Virtualization: qemu`），比第 1 章的 `uname -a` 更直观。改名立即生效，写在 `/etc/hostname` 里，重启后也保持；但当前终端的提示符要重新登录（或运行 `exec bash`）才会变。演示完记得改回来：`sudo hostnamectl set-hostname xinghuo`。

!!! tip "云服务器改主机名，重启后又变回去了？"
    云服务器由 cloud-init 程序在开机时设置主机名。如果改名后重启又变回原样，把 `/etc/cloud/cloud.cfg` 里的 `preserve_hostname: false` 改成 `true`。

### 9.4.2 `/etc/hosts`：自己的小电话簿 { #942 }

每次输入 `203.0.113.10` 太麻烦，小许想用名字 `xinghuo` 连服务器。在他的电脑上先试一下：

```text
xiaoxu@laptop:~$ ping -c 2 xinghuo
ping: xinghuo: Name or service not known
```

xinghuo 不是公开的域名，DNS 查不到。这时可以在本机的 `/etc/hosts` 里加一行“名字和地址”的对应，相当于在自己的小本子上记个电话号码。电脑翻译名字时**先查 hosts，再问 DNS**：

```text
xiaoxu@laptop:~$ echo "203.0.113.10  xinghuo" | sudo tee -a /etc/hosts
[sudo] password for xiaoxu:
203.0.113.10  xinghuo
xiaoxu@laptop:~$ tail -2 /etc/hosts
203.0.113.100   laptop
203.0.113.10  xinghuo
xiaoxu@laptop:~$ ping -c 2 xinghuo
PING xinghuo (203.0.113.10) 56(84) bytes of data.
64 bytes from xinghuo (203.0.113.10): icmp_seq=1 ttl=64 time=0.941 ms
64 bytes from xinghuo (203.0.113.10): icmp_seq=2 ttl=64 time=0.060 ms

--- xinghuo ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 0.060/0.500/0.941/0.440 ms
```

格式是“IP 地址、空格、名字”，一行一条。这里用 `sudo tee -a`（追加）而不是 `sudo echo … >>`，原因第 5 章讲过：重定向不受 `sudo` 管。也可以 `sudo vim /etc/hosts` 直接编辑。

!!! note "Windows 的 hosts 文件"
    Windows 也有 hosts 文件，在 `C:\Windows\System32\drivers\etc\hosts`，要用“以管理员身份运行”的记事本打开编辑，格式相同。WSL 默认会根据它自动生成 WSL 里的 `/etc/hosts`。

### 9.4.3 固定 IP：netplan { #943 }

`ip addr` 里的 `dynamic` 说明服务器的地址是 DHCP 自动分配的，理论上下次可能变。服务器的地址一变，大家就找不到它了，所以网络中心要求改成**固定 IP**（静态 IP）。

Ubuntu 用 **netplan** 管理网络配置<sup class="cite">[[3]](#ref9-3)</sup>，配置文件在 `/etc/netplan/` 下，用 YAML 格式书写：

```text
xiaoxu@xinghuo:~$ ls /etc/netplan/
50-cloud-init.yaml
xiaoxu@xinghuo:~$ sudo cat /etc/netplan/50-cloud-init.yaml
network:
  version: 2
  ethernets:
    ens4:
      match:
        macaddress: "52:54:00:12:34:56"
      dhcp4: true
      dhcp6: true
      set-name: "ens4"
```

`dhcp4: true` 就是“IPv4 地址自动获取”。改之前**先备份**：`sudo cp /etc/netplan/50-cloud-init.yaml ~/50-cloud-init.yaml.bak`。然后 `sudo vim /etc/netplan/50-cloud-init.yaml`，把内容改成下面这样（随书源码 `labs/ch09/50-static.yaml`）：

```yaml
network:
  version: 2
  ethernets:
    ens4:                      # ← 改这里：你的网卡名（ip -br addr 查看）
      dhcp4: false             # 关闭自动获取
      addresses:
        - 10.0.2.15/24         # ← 改这里：固定的 IP 地址和前缀长度
      routes:
        - to: default          # 默认路由……
          via: 10.0.2.2        # ← 改这里：……交给网关
      nameservers:
        addresses:
          - 10.0.2.3           # ← 改这里：DNS 服务器，可以写多个
```

YAML 用**缩进**表示层级，就像 Python 一样：同一层的项目必须对齐，**只能用空格，不能用 Tab**，每层通常缩进 2 个空格；`- ` 开头表示列表里的一项。缩进错一个空格，netplan 就会报错。小许第一次就把 `routes:` 少缩进了一格：

```text
xiaoxu@xinghuo:~$ sudo netplan apply
/etc/netplan/50-cloud-init.yaml:8:6: Invalid YAML: inconsistent indentation:
     routes:
     ^
```

报错指明了第 8 行第 6 列缩进不一致，`^` 指着出错的位置。改好后，**先用 `netplan try` 试一试**，不要直接 `apply`：

```text
xiaoxu@xinghuo:~$ sudo netplan try
Do you want to keep these settings?


Press ENTER before the timeout to accept the new configuration


Changes will revert in 118 seconds
Configuration accepted.
```

`netplan try` 会先应用新配置，然后倒计时 120 秒：如果网络正常、你还能操作，按回车确认（`Configuration accepted.`）；如果配错了导致远程连接断开，你按不了回车，时间一到它会**自动恢复**原来的配置。远程改网络时，这个“后悔药”能救命。确认后检查：

```text
xiaoxu@xinghuo:~$ ip addr show ens4
2: ens4: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 52:54:00:12:34:56 brd ff:ff:ff:ff:ff:ff
    altname enp0s3
    inet 10.0.2.15/24 brd 10.0.2.255 scope global ens4
       valid_lft forever preferred_lft forever
    ……
xiaoxu@xinghuo:~$ ip route
default via 10.0.2.2 dev ens4 proto static 
10.0.2.0/24 dev ens4 proto kernel scope link src 10.0.2.15 
```

`dynamic` 不见了，`valid_lft forever` 表示地址永久有效；路由变成了 `proto static`（手工配置）。

!!! danger "小心：远程修改网络配置"
    改错 IP、网关可能让你再也连不上服务器。① 改之前备份；② 用 `netplan try` 代替 `netplan apply`；③ 云服务器的内网地址由云平台分配，**不要**自己改成固定 IP，需要固定就在云控制台里设置；④ 机房服务器最好有人在旁边，或者有云控制台、远程管理卡等“后门”可用。

!!! note "openEuler 怎么做"
    openEuler 用 NetworkManager 管网络，命令是 `nmcli`。查看连接：`nmcli connection show`；设固定 IP（连接名以 show 的结果为准，常见为网卡名）：

    ```bash
    sudo nmcli connection modify ens3 ipv4.method manual \
        ipv4.addresses 10.0.2.15/24 ipv4.gateway 10.0.2.2 ipv4.dns 10.0.2.3
    sudo nmcli connection up ens3
    ```

    配置保存在 `/etc/NetworkManager/system-connections/` 下。也可以用菜单式的 `nmtui`，用方向键选择、填写，更适合初学者。本框命令未在编者环境中实测，以 openEuler 官方文档<sup class="cite">[[7]](#ref9-7)</sup>为准。

!!! cert "证书考点 · HCIA-openEuler · 网络管理"
    `ip addr`、`ip route` 查看网络，`hostnamectl` 修改主机名，`/etc/hosts` 的作用，用 `nmcli` 配置静态 IP（`ipv4.method manual`、`ipv4.addresses`、`ipv4.gateway`、`ipv4.dns`）和激活连接，属于“存储与网络管理—网络管理”部分。详见[证书考点对照](../../certificate.md)。

## 9.5 远程登录：SSH { #95 }

### 9.5.1 第一次登录 { #951 }

[**SSH**](../../appendix/glossary.md#g-SSH "加密的远程登录协议和工具，可以在自己的电脑上安全地操作远方的服务器、传文件"){ .term }（Secure Shell，安全外壳）让你在自己的电脑上打开一个终端，操作远方的服务器，就像坐在它面前一样；传输的内容全部加密，别人截获了也看不懂。服务器上运行的是 sshd 服务（Ubuntu 里服务名叫 `ssh`，9.3 节 `ss` 里监听 22 端口的就是它），自己电脑上用的是 `ssh` 命令。

!!! tip "在哪里输入 ssh 命令"
    - **Windows 10/11**：自带 ssh 命令，打开 PowerShell 或“终端”直接输入即可；WSL 里的 Ubuntu 也有。
    - **macOS、Linux**：打开终端直接用。
    - 服务器上要有 sshd：Ubuntu Server 和云服务器默认装好了；桌面版 Ubuntu 和 WSL 要先 `sudo apt install openssh-server`。

登录的格式是 `ssh 用户名@服务器地址`。小许在自己的电脑上第一次连接服务器：

```text
xiaoxu@laptop:~$ ssh xiaoxu@203.0.113.10
The authenticity of host '203.0.113.10 (203.0.113.10)' can't be established.
ED25519 key fingerprint is SHA256:P+9CVYpo0kfzQg9mw3wwULVGLl6LnNd2D5QdNpYUtIE.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '203.0.113.10' (ED25519) to the list of known hosts.
xiaoxu@203.0.113.10's password:
Welcome to Ubuntu 24.04.5 LTS (GNU/Linux 6.8.0-147-generic x86_64)
……
  System load:           0.5
  Usage of /:            23.4% of 18.33GB
  Memory usage:          10%
  Swap usage:            0%
  Processes:             144
  Users logged in:       0
  IPv4 address for ens4: 10.0.2.15
……
18 updates can be applied immediately.
10 of these updates are standard security updates.
To see these additional updates run: apt list --upgradable
……
xiaoxu@xinghuo:~$
```

逐段看：

1. **指纹提示。** 第一次连接某台服务器时，ssh 不认识它，会显示服务器的“指纹”（fingerprint，服务器身份证的摘要），问你是否信任。正规做法是向管理员核对指纹；确认后输入完整的 `yes`（只输 `y` 不行），ssh 把它记进自己电脑的 `~/.ssh/known_hosts`，以后不再问。
2. **输入密码。** 输入时屏幕上什么都不显示（和 `sudo` 一样），输完按回车。
3. **欢迎信息。** 登录成功后显示系统版本、负载、硬盘和内存使用率（第 8 章学过），以及有多少更新可以安装。
4. **提示符变了。** 从 `xiaoxu@laptop` 变成了 `xiaoxu@xinghuo`：现在输入的每条命令都在服务器上执行。**动手前先看一眼提示符**，别把要在服务器上运行的命令敲在自己电脑上，反过来更危险。

用完输入 `exit`（或按 `Ctrl+D`）退出，回到自己的电脑：

```text
xiaoxu@xinghuo:~$ exit
logout
Connection to 203.0.113.10 closed.
xiaoxu@laptop:~$
```

只想在服务器上执行一条命令，可以把命令直接写在后面，执行完自动退出：`ssh xiaoxu@203.0.113.10 uptime`。服务器的 SSH 不在 22 端口时（有的云服务器会改端口），用 `-p` 指定：`ssh -p 2222 xiaoxu@地址`。

!!! warning "考点"
    `ssh 用户名@地址` 的格式，`-p` 指定端口；首次连接的指纹提示与 `~/.ssh/known_hosts` 的作用；SSH 默认端口 22；服务端是 sshd，配置文件 `/etc/ssh/sshd_config`。

### 9.5.2 密钥登录：用钥匙代替密码 { #952 }

密码有两个问题：太简单容易被猜中（9.8 节会看到扫描程序整天在试），太复杂又记不住。更好的办法是**密钥登录**。

[**密钥对**](../../appendix/glossary.md#g-密钥对 "一起生成的私钥和公钥，公钥像锁可以公开，私钥像钥匙只能自己保管"){ .term }是一起生成的两个文件：

- **公钥**（public key）像一把**锁**：可以随便复制给别人，装在任意多台服务器的门上；
- **私钥**（private key）像这把锁的**钥匙**：只保存在自己电脑上，绝对不能给别人。

把锁（公钥）装到服务器上，以后登录时，服务器出一道随机题，你的电脑用钥匙（私钥）签名作答，服务器用锁核对，对上了就放行。**私钥从不在网络上传输**，所以比密码安全得多，而且不用再输密码<sup class="cite">[[2]](#ref9-2)</sup>。

**第 1 步：在自己的电脑上生成密钥对。** 运行 `ssh-keygen`，三个问题都直接按回车：

```text
xiaoxu@laptop:~$ ssh-keygen -t ed25519 -C "xiaoxu@laptop"
Generating public/private ed25519 key pair.
Enter file in which to save the key (/home/xiaoxu/.ssh/id_ed25519):
Enter passphrase (empty for no passphrase):
Enter same passphrase again:
Your identification has been saved in /home/xiaoxu/.ssh/id_ed25519
Your public key has been saved in /home/xiaoxu/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:95LqbC+/ZcshzCHIt9uB4QTgsDJKYvWt3TwBmyRdxt8 xiaoxu@laptop
The key's randomart image is:
+--[ED25519 256]--+
|  .....ooo       |
|  .+..+.=.       |
|+o. ...+ .. .    |
|=o   .ooo .. E   |
|.    .o.S+o      |
|       + O.+     |
|        + B =    |
|       .o+ B o   |
|       o=+=.o    |
+----[SHA256]-----+
xiaoxu@laptop:~$ ls -l ~/.ssh
total 16
-rw------- 1 xiaoxu xiaoxu 399 Nov  1 15:18 id_ed25519
-rw-r--r-- 1 xiaoxu xiaoxu  95 Nov  1 15:18 id_ed25519.pub
-rw------- 1 xiaoxu xiaoxu 978 Nov  1 15:11 known_hosts
-rw-r--r-- 1 xiaoxu xiaoxu 142 Nov  1 15:11 known_hosts.old
xiaoxu@laptop:~$ cat ~/.ssh/id_ed25519.pub
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGcWGOfsY6sYNlW1vEqbsEbhA0oAIsc9huZBCJFYHYJk xiaoxu@laptop
```

| 选项或问题 | 含义 |
|---|---|
| `-t ed25519` | 密钥类型。ed25519 又短又安全，是现在推荐的类型；老系统可以用 `-t rsa -b 4096` |
| `-C "xiaoxu@laptop"` | 注释，写在公钥末尾，方便在服务器上认出这是谁的哪台电脑 |
| 保存位置 | 默认 `~/.ssh/id_ed25519`，直接回车 |
| passphrase | 给私钥再加一道密码。留空最方便；加上更安全（私钥文件被偷了也用不了），但每次登录要输入它 |

生成了两个文件：`id_ed25519` 是私钥（权限 600，只有自己能读），`id_ed25519.pub` 是公钥（`.pub` 就是 public）。公钥只有一行，以 `ssh-ed25519` 开头。

**第 2 步：把公钥装到服务器上。** 用 `ssh-copy-id`，这是最后一次输入服务器密码：

```text
xiaoxu@laptop:~$ ssh-copy-id xiaoxu@203.0.113.10
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/xiaoxu/.ssh/id_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
xiaoxu@203.0.113.10's password:

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh 'xiaoxu@203.0.113.10'"
and check to make sure that only the key(s) you wanted were added.
```

`ssh-copy-id` 做的事很简单：把公钥追加到服务器上 `~/.ssh/authorized_keys`（“授权的公钥”）文件的末尾，并把权限设置正确。这个文件每行一把锁，一个人可以有多台电脑，一台服务器也可以装多个人的锁。

**第 3 步：试一试。**

```text
xiaoxu@laptop:~$ ssh xiaoxu@203.0.113.10
……
Last login: Sun Nov  1 15:11:57 2026 from 203.0.113.100
xiaoxu@xinghuo:~$ tail -1 ~/.ssh/authorized_keys
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGcWGOfsY6sYNlW1vEqbsEbhA0oAIsc9huZBCJFYHYJk xiaoxu@laptop
```

没有问密码就直接登录了。服务器上 `authorized_keys` 的最后一行，和小许电脑上的公钥一字不差。

!!! tip "Windows 上没有 ssh-copy-id"
    在 Windows 的 PowerShell 里，`ssh-keygen` 的用法完全相同（密钥保存在 `C:\Users\你的用户名\.ssh\`），但没有 `ssh-copy-id`。可以用下面这条命令代替（`← 改这里`）：

    ```powershell
    type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh xiaoxu@203.0.113.10 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
    ```

    它把公钥的内容通过管道传给服务器，在服务器上追加到 `authorized_keys`。

下面的动画把密钥登录的过程一步步画了出来。先看“① 准备钥匙”，再看“② 密钥登录”，然后试试“③ 门上没有你的锁”和“④ 服务器指纹变了”两种失败的情况。

<iframe class="sim-frame" src="../../sims/ssh-key/main.html" height="720" loading="lazy" title="SSH 密钥登录"></iframe>

动画：SSH 密钥登录。选择场景后点“下一步”，看小许的电脑和服务器之间交换了什么；注意私钥始终没有离开小许的电脑。
{ .sim-caption }

!!! danger "小心：私钥就是你的身份"
    私钥文件 `id_ed25519` 谁拿到谁就能登录你的所有服务器。不要发到群里、不要上传到 GitHub、不要拷到公用电脑上。不小心泄露了，马上到每台服务器的 `~/.ssh/authorized_keys` 里删掉对应的公钥那一行，再重新生成一对。

### 9.5.3 给服务器起个简称：`~/.ssh/config` { #953 }

每次输入 `ssh xiaoxu@203.0.113.10` 还是很长。在自己电脑上创建 `~/.ssh/config`，写上：

```text
xiaoxu@laptop:~$ cat ~/.ssh/config
Host xinghuo
    HostName 203.0.113.10
    User xiaoxu
xiaoxu@laptop:~$ ssh xinghuo hostname
xinghuo
```

`Host` 后面是你起的简称，`HostName` 是真正的地址，`User` 是登录用户名；端口不是 22 时再加一行 `Port 2222`。以后 `ssh xinghuo` 就行了，下一节的 `scp`、`rsync` 也认这个简称。这个文件只有自己能读写（`chmod 600 ~/.ssh/config`）。注意它只对 ssh 系列命令有效，`ping xinghuo` 要靠 9.4.2 节的 hosts。

### 9.5.4 关闭密码登录和 root 远程登录 { #954 }

密钥登录配好后，密码登录就成了唯一的“破绽”：扫描程序可以不停地猜密码。网络中心要求**关闭密码登录**，同时**禁止 root 直接远程登录**（root 权限太大，大家都用自己的账号登录，需要时再 `sudo`，第 5 章）。

sshd 的配置文件是 `/etc/ssh/sshd_config`。先看看相关的几行：

```text
xiaoxu@xinghuo:~$ sudo grep -n -E "^#?(PermitRootLogin|PasswordAuthentication)|^Include" /etc/ssh/sshd_config
12:Include /etc/ssh/sshd_config.d/*.conf
42:#PermitRootLogin prohibit-password
66:#PasswordAuthentication yes
```

`#` 开头的是注释（显示的是默认值）。用 vim 把这两行改成下面这样（去掉 `#`，改值），也可以用 `sed` 一步改好：

```text
xiaoxu@xinghuo:~$ sudo sed -i -e "s/^#PermitRootLogin prohibit-password/PermitRootLogin no/" -e "s/^#PasswordAuthentication yes/PasswordAuthentication no/" /etc/ssh/sshd_config
xiaoxu@xinghuo:~$ sudo grep -n -E "^#?(PermitRootLogin|PasswordAuthentication)" /etc/ssh/sshd_config
42:PermitRootLogin no
66:PasswordAuthentication no
```

改完别急着重启，先用 `sshd -T` 看 sshd **实际生效**的设置：

```text
xiaoxu@xinghuo:~$ sudo sshd -T | grep -E "^(permitrootlogin|passwordauthentication)"
permitrootlogin no
passwordauthentication yes
```

奇怪，密码登录还是 `yes`！原因在第 12 行的 `Include`：sshd 会先读 `/etc/ssh/sshd_config.d/` 目录下的文件，**同一个设置以最先读到的为准**<sup class="cite">[[4]](#ref9-4)</sup>。找一找是谁设置的：

```text
xiaoxu@xinghuo:~$ sudo grep -r PasswordAuthentication /etc/ssh/sshd_config.d/
/etc/ssh/sshd_config.d/50-cloud-init.conf:PasswordAuthentication yes
```

原来安装系统时生成的 `50-cloud-init.conf` 里写着 `yes`，它比主配置文件先被读到。把它也改成 `no`，再检查一遍：

```text
xiaoxu@xinghuo:~$ sudo sed -i "s/^PasswordAuthentication yes/PasswordAuthentication no/" /etc/ssh/sshd_config.d/50-cloud-init.conf
xiaoxu@xinghuo:~$ sudo sshd -T | grep -E "^(permitrootlogin|passwordauthentication)"
permitrootlogin no
passwordauthentication no
xiaoxu@xinghuo:~$ sudo sshd -t && sudo systemctl restart ssh
xiaoxu@xinghuo:~$ systemctl is-active ssh
active
```

`sshd -t`（小写 t）检查配置文件有没有语法错误，没输出就是没问题；`&&` 保证检查通过才重启（第 4 章）。

**不要退出当前的连接！** 另开一个终端窗口，测试新设置：

```text
xiaoxu@laptop:~$ ssh xinghuo uptime
 15:23:06 up 45 min,  1 user,  load average: 0.73, 0.60, 0.56
xiaoxu@laptop:~$ ssh -o PubkeyAuthentication=no xiaoxu@203.0.113.10
xiaoxu@203.0.113.10: Permission denied (publickey).
xiaoxu@laptop:~$ ssh root@203.0.113.10
root@203.0.113.10: Permission denied (publickey).
```

第一条用密钥，正常登录；第二条故意不用密钥（模拟没有钥匙的人），被拒绝了，括号里只剩 `publickey`，说明服务器只接受密钥；第三条用 root 登录，也被拒绝。三条都符合预期，才可以关掉原来的窗口。

!!! danger "小心：别把自己锁在门外"
    改 sshd 配置、开防火墙之前，**一定先确认密钥登录能用**，并且**保留一个已经登录的窗口**，在另一个窗口测试通过后再关闭它。万一配错，用保留的窗口改回来。云服务器还可以通过控制台的“远程连接（VNC）”登录救急。

!!! warning "考点"
    `ssh-keygen` 生成密钥对、`ssh-copy-id` 上传公钥；私钥与公钥的分工，公钥保存在服务器的 `~/.ssh/authorized_keys`；`/etc/ssh/sshd_config` 中 `PasswordAuthentication no`、`PermitRootLogin no` 的作用；改完要重启 ssh 服务。

## 9.6 传文件：`scp` 和 `rsync` { #96 }

小周在自己电脑上整理了一批新的评论数据，要传到服务器上；小许也想把服务器上的配置文件拷回来看看。SSH 自带两个传文件的工具。

### 9.6.1 `scp`：远程复制 { #961 }

`scp`（secure copy）的用法和 `cp` 几乎一样，只是远程的位置写成 `服务器:路径`（服务器可以是 `用户@地址`，也可以是 `~/.ssh/config` 里的简称）：

```text
xiaoxu@laptop:~$ scp ~/reviews/new_reviews_01.csv xinghuo:~/xinghuo/data/
new_reviews_01.csv                                                100%   32     4.6KB/s   00:00
xiaoxu@laptop:~$ scp -r ~/reviews xinghuo:/tmp/
new_reviews_03.csv                                                100%   32     3.5KB/s   00:00
new_reviews_02.csv                                                100%   32    12.8KB/s   00:00
new_reviews_01.csv                                                100%   32     8.9KB/s   00:00
xiaoxu@laptop:~$ scp xinghuo:/etc/nginx/sites-available/default ./nginx-default
default                                                           100% 2412   214.3KB/s   00:00
xiaoxu@laptop:~$ ls -l nginx-default
-rw-r--r-- 1 xiaoxu xiaoxu 2412 Nov  1 15:21 nginx-default
```

| 命令 | 方向 |
|---|---|
| `scp 本地文件 服务器:目标目录/` | 上传：电脑 → 服务器 |
| `scp -r 本地目录 服务器:目标目录/` | 上传整个目录（`-r`，和 `cp -r` 一样） |
| `scp 服务器:远程文件 本地目录` | 下载：服务器 → 电脑 |

每传一个文件显示一行进度：文件名、完成百分比、大小、速度、用时。**记住：`scp` 命令在自己的电脑上运行**，不是登录服务器之后再运行。冒号不能省，`scp a.csv xinghuo` 会在本地复制出一个叫 xinghuo 的文件。

### 9.6.2 `rsync`：只传有变化的部分 { #962 }

数据目录越来越大，每次都用 `scp -r` 全部重传太慢。`rsync` 会先比较两边，**只传新增和修改过的文件**：

```text
xiaoxu@laptop:~$ rsync -av ~/reviews/ xinghuo:~/xinghuo/data/reviews/
sending incremental file list
created directory /home/xiaoxu/xinghuo/data/reviews
./
new_reviews_01.csv
new_reviews_02.csv
new_reviews_03.csv

sent 352 bytes  received 132 bytes  74.46 bytes/sec
total size is 96  speedup is 0.20
xiaoxu@laptop:~$ echo "电池不耐用,差评" > ~/reviews/new_reviews_04.csv
xiaoxu@laptop:~$ rsync -av ~/reviews/ xinghuo:~/xinghuo/data/reviews/
sending incremental file list
./
new_reviews_04.csv

sent 223 bytes  received 38 bytes  40.15 bytes/sec
total size is 119  speedup is 0.46
```

第一次传了 3 个文件；新加一个文件后再运行，只传了新的 `new_reviews_04.csv`。`-a`（archive，归档）表示连同子目录一起传，并保留权限和修改时间；`-v`（verbose）显示传了哪些文件。

注意源目录末尾的 `/`：`~/reviews/` 表示“reviews **里面的内容**”，`~/reviews` 表示“reviews 这个目录本身”（会在目标里再建一层 reviews）。初学时统一给两边都加上 `/`，最不容易错。第 10 章的备份脚本也可以用 `rsync` 把数据同步到另一台服务器。

!!! tip "图形界面的工具"
    不习惯命令行的同学，Windows 上可以用 **MobaXterm**、**WinSCP** 等工具：左边是自己的电脑，右边是服务器，直接拖文件。写代码时推荐 **VS Code** 的 **Remote - SSH** 扩展：在 VS Code 里直接打开服务器上的文件夹编辑、开终端，用的就是本章配置的 SSH 密钥和 `~/.ssh/config`。

## 9.7 防火墙：只开需要的门 { #97 }

### 9.7.1 ufw 入门 { #971 }

[**防火墙**](../../appendix/glossary.md#g-防火墙 "按规则决定哪些网络连接可以进出主机的程序，规则从上往下匹配，Ubuntu 用 ufw，openEuler 用 firewalld"){ .term }像小区门口的门卫，手里拿着一张名单（规则），来访者对上名单才放进来。服务器上开的服务越多，被攻击的机会越多；防火墙让外面只能访问你**明确放行**的端口，其他一律挡在门外。

Linux 内核自带防火墙功能，直接配置比较复杂。Ubuntu 提供了一个简单的前端 **ufw**（Uncomplicated Firewall，“不复杂的防火墙”），默认已安装但没有启用：

```text
xiaoxu@xinghuo:~$ sudo ufw status
Status: inactive
xiaoxu@xinghuo:~$ sudo ufw app list
Available applications:
  Nginx Full
  Nginx HTTP
  Nginx HTTPS
  OpenSSH
```

`app list` 列出的是软件安装时登记的“应用配置”，`OpenSSH` 就代表 22 端口，`Nginx HTTP` 代表 80 端口，用名字比记端口号方便。

!!! danger "小心：启用防火墙前，先放行 SSH"
    ufw 启用后默认拒绝所有进来的连接。如果你是远程登录的，**没放行 22 端口就启用，当前连接马上就断，再也连不上**（只能去机房或用云控制台救）。所以顺序一定是：先 `allow OpenSSH`，再 `enable`。

按网络中心的要求，只放行 SSH 和网页：

```text
xiaoxu@xinghuo:~$ sudo ufw allow OpenSSH
Rules updated
Rules updated (v6)
xiaoxu@xinghuo:~$ sudo ufw allow 80/tcp
Rules updated
Rules updated (v6)
xiaoxu@xinghuo:~$ sudo ufw enable
Command may disrupt existing ssh connections. Proceed with operation (y|n)? y
Firewall is active and enabled on system startup
```

每条规则同时加了 IPv4 和 IPv6 两份（`(v6)`）。启用时 ufw 提醒“可能中断现有的 SSH 连接”，因为已经放行了 OpenSSH，放心输入 `y`。`enabled on system startup` 表示开机自动启用。查看规则：

```text
xiaoxu@xinghuo:~$ sudo ufw status verbose
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
22/tcp (OpenSSH)           ALLOW IN    Anywhere
80/tcp                     ALLOW IN    Anywhere
22/tcp (OpenSSH (v6))      ALLOW IN    Anywhere (v6)
80/tcp (v6)                ALLOW IN    Anywhere (v6)
```

`Default` 一行是默认策略：**进来的一律拒绝**（deny incoming），出去的一律放行（allow outgoing），所以服务器自己上网、`apt` 装软件都不受影响。下面每一行是一条规则：`To` 是目标端口，`Action` 是动作，`From` 是来源，`Anywhere` 表示任何地址。

### 9.7.2 试一试：防火墙挡住了什么 { #972 }

小周想临时在服务器上开个 8001 端口给大家下载文件。他用 Python 自带的简易网页服务器（`python3 -m http.server 8001`，会把当前目录变成可以下载的网页）在服务器上启动了服务，`ss` 显示它在监听：

```text
xiaoxu@xinghuo:~$ ss -tln | grep 8001
LISTEN 0      5            0.0.0.0:8001      0.0.0.0:*
```

监听地址是 `0.0.0.0`，按 9.3 节的说法外面应该能连。可是小许在自己电脑上访问，等了两分多钟才报错：

```text
xiaoxu@laptop:~$ curl -I http://203.0.113.10:8001
curl: (28) Failed to connect to 203.0.113.10 port 8001 after 133954 ms: Couldn't connect to server
```

这就是 9.2.3 节说的“一直等到超时”：数据包在服务器门口被防火墙**悄悄丢掉**了，连一句“拒绝”都不回。（编者的服务器是虚拟机，外面的连接要经过宿主机转发，这条输出是在宿主机上同样丢弃数据包后实测得到的，和 ufw 丢弃的效果一致。）在服务器上放行 8001 后再试：

```text
xiaoxu@xinghuo:~$ sudo ufw allow 8001/tcp
Rule added
Rule added (v6)
```

```text
xiaoxu@laptop:~$ curl -I http://203.0.113.10:8001
HTTP/1.0 200 OK
Server: SimpleHTTP/0.6 Python/3.12.3
Date: Sun, 01 Nov 2026 07:26:30 GMT
……
```

马上就通了。用完要把规则删掉，删除有两种方法。先看带编号的规则列表：

```text
xiaoxu@xinghuo:~$ sudo ufw status numbered
Status: active

     To                         Action      From
     --                         ------      ----
[ 1] OpenSSH                    ALLOW IN    Anywhere
[ 2] 80/tcp                     ALLOW IN    Anywhere
[ 3] 8001/tcp                   ALLOW IN    Anywhere
[ 4] OpenSSH (v6)               ALLOW IN    Anywhere (v6)
[ 5] 80/tcp (v6)                ALLOW IN    Anywhere (v6)
[ 6] 8001/tcp (v6)              ALLOW IN    Anywhere (v6)

xiaoxu@xinghuo:~$ sudo ufw delete 6
Deleting:
 allow 8001/tcp
Proceed with operation (y|n)? y
Rule deleted (v6)
xiaoxu@xinghuo:~$ sudo ufw delete allow 8001/tcp
Rule deleted
Could not delete non-existent rule (v6)
```

按编号删（`delete 6`）一次只删一行，所以只删掉了 v6 那一份；而且每删一条，后面的编号都会变，删之前要重新 `status numbered` 看一下。按内容删（`delete allow 8001/tcp`，就是在添加时的命令前加 `delete`）会把 v4、v6 一起删掉；这里 v6 已经被删了，所以提示 `Could not delete non-existent rule (v6)`，不要紧。**推荐按内容删**。

### 9.7.3 规则的顺序 { #973 }

小许在登录记录（9.8 节）里发现 203.0.113.66 一直在试探服务器，想把这个地址整个封掉。ufw 的规则是**从上往下逐条比较，第一条对上的说了算，后面的不再看**<sup class="cite">[[5]](#ref9-5)</sup>。如果用 `sudo ufw deny from 203.0.113.66`，新规则会加在最后，排在“允许任何人访问 22 端口”后面，它来连 22 端口时先对上了 `OpenSSH ALLOW`，封锁就不起作用。所以要用 `insert 1` 插到最前面：

```text
xiaoxu@xinghuo:~$ sudo ufw insert 1 deny from 203.0.113.66
Rule inserted
xiaoxu@xinghuo:~$ sudo ufw status numbered
Status: active

     To                         Action      From
     --                         ------      ----
[ 1] Anywhere                   DENY IN     203.0.113.66
[ 2] OpenSSH                    ALLOW IN    Anywhere
[ 3] 80/tcp                     ALLOW IN    Anywhere
[ 4] OpenSSH (v6)               ALLOW IN    Anywhere (v6)
[ 5] 80/tcp (v6)                ALLOW IN    Anywhere (v6)

```

用下面的动画体会规则的匹配顺序。先选“只放行 22 和 80”，分别发送几种数据包；再比较“deny 加在最后”和“deny 插到最前”两组规则下，“可疑 IP 试 SSH”的结果有什么不同。

<iframe class="sim-frame" src="../../sims/fw-rules/main.html" height="700" loading="lazy" title="防火墙规则匹配"></iframe>

动画：防火墙规则匹配。选择来访的数据包后点“发送”，看它从第 1 条规则开始逐条比较；也可以自己添加、删除规则，或者关掉防火墙看看。
{ .sim-caption }

常用的 ufw 命令汇总：

| 命令 | 作用 |
|---|---|
| `sudo ufw allow 端口/tcp` | 放行某个端口，如 `allow 80/tcp` |
| `sudo ufw allow 应用名` | 按应用配置放行，如 `allow OpenSSH` |
| `sudo ufw allow from 地址 to any port 端口` | 只允许某个地址访问某端口，如只让学校网段访问 22 |
| `sudo ufw deny 端口` 或 `deny from 地址` | 拒绝某端口或某来源 |
| `sudo ufw insert 1 规则` | 把规则插到第 1 条 |
| `sudo ufw delete 规则` 或 `delete 编号` | 删除规则 |
| `sudo ufw status`、`status verbose`、`status numbered` | 查看状态和规则 |
| `sudo ufw enable`、`disable` | 启用、停用防火墙 |

!!! note "openEuler 怎么做"
    openEuler 默认用 **firewalld**，命令是 `firewall-cmd`，而且**默认已经启用**，只放行了 SSH 等少数服务。常用命令：

    ```bash
    sudo firewall-cmd --state                              # 是否在运行：running
    sudo firewall-cmd --list-all                           # 查看当前放行的服务和端口
    sudo firewall-cmd --permanent --add-service=http       # 放行 http（80 端口）
    sudo firewall-cmd --permanent --add-port=8001/tcp      # 放行 8001 端口
    sudo firewall-cmd --permanent --remove-port=8001/tcp   # 删除
    sudo firewall-cmd --reload                             # 重新加载，让 --permanent 的修改生效
    ```

    注意 `--permanent`（永久）和 `--reload` 要配合使用：不加 `--permanent` 的修改立即生效但重启后丢失；加了 `--permanent` 要 `--reload` 才生效。本框命令未在编者环境中实测，以 openEuler 官方文档为准。

!!! cert "证书考点 · HCIA-openEuler · 网络管理与安全"
    firewalld 的启停（`systemctl`）、`firewall-cmd` 查看规则、放行服务和端口、`--permanent` 与 `--reload` 的配合；SSH 服务的配置文件和密钥登录。详见[证书考点对照](../../certificate.md)。

## 9.8 安全基础 { #98 }

### 9.8.1 谁登录过服务器 { #981 }

```text
xiaoxu@xinghuo:~$ who
xiaoxu   pts/0        2026-11-01 15:11 (203.0.113.100)
xiaoxu@xinghuo:~$ last -n 3
xiaoxu   pts/0        203.0.113.100    Sun Nov  1 15:11   still logged in
xiaoxu   pts/0        203.0.113.10     Sun Nov  1 15:10 - 15:10  (00:00)
reboot   system boot  6.8.0-147-generi Sun Nov  1 14:38   still running
```

`who` 显示**现在**谁在线，括号里是从哪个地址登录的；`last` 显示**历史**登录记录（`-n 3` 只看最近 3 条），`still logged in` 表示还没退出，`reboot` 行是开机记录。看到不认识的用户或地址，就要警惕了。

更详细的记录在 `/var/log/auth.log`（认证日志，要 `sudo` 才能看）。网络中心说的“扫描程序”在这里留下了痕迹：

```text
xiaoxu@xinghuo:~$ sudo grep -E "Accepted|Invalid user" /var/log/auth.log | tail -4
2026-11-01T15:22:54.118217+08:00 xinghuo sshd[4635]: Accepted publickey for xiaoxu from 203.0.113.100 port 37426 ssh2: ED25519 SHA256:95LqbC+/ZcshzCHIt9uB4QTgsDJKYvWt3TwBmyRdxt8
2026-11-01T15:23:18.367096+08:00 xinghuo sshd[4699]: Invalid user admin from 203.0.113.100 port 53504
2026-11-01T15:23:19.372915+08:00 xinghuo sshd[4707]: Invalid user test from 203.0.113.100 port 40042
2026-11-01T15:23:20.284787+08:00 xinghuo sshd[4710]: Invalid user oracle from 203.0.113.100 port 40058
```

`Accepted publickey for xiaoxu` 是小许用密钥成功登录，后面还记着用的是哪把密钥（指纹和 9.5.2 节生成的一致）；`Invalid user admin` 是有人用不存在的用户名 admin 尝试登录。（这几条是编者为了演示，在小许的电脑上故意用 admin、test、oracle 试的。）服务器一旦有公网地址，几分钟内就会出现大量这样的记录，来自世界各地的自动扫描程序，它们专门猜 admin、root、test 这些常见用户名和弱密码。关闭密码登录后，它们怎么猜都没用。

### 9.8.2 再加几道锁 { #982 }

- **fail2ban（了解）。** 一个自动“拉黑”的工具：它盯着 `auth.log`，发现某个地址短时间内多次登录失败，就自动加一条防火墙规则封禁它一段时间。安装：`sudo apt install fail2ban`，Ubuntu 上装好后默认就会保护 SSH。已经关闭密码登录的服务器，它不是必需的。
- **及时更新。** 登录欢迎信息里的 `10 of these updates are standard security updates` 是在提醒你有安全更新。`apt list --upgradable` 查看，`sudo apt update && sudo apt upgrade` 安装（第 6 章）。Ubuntu 默认开启了**自动安装安全更新**（unattended-upgrades 服务），可以用 `systemctl is-enabled unattended-upgrades` 确认，显示 `enabled` 即可。
- **AppArmor 和 SELinux（了解）。** 它们给每个程序划定“只能访问哪些文件”的范围，程序就算被攻破，也做不了范围以外的事。Ubuntu 默认用 AppArmor（`sudo aa-status` 第一行显示 `apparmor module is loaded.`），openEuler 默认用 SELinux（`getenforce` 显示 `Enforcing` 表示已开启）。遇到“权限都对，程序还是报 Permission denied”时，可能是它们在拦，要看相应的日志，不要一关了之。
- **最小原则。** 不用的服务停掉并禁用（`systemctl disable --now`，第 7 章），不用的端口不开，不用的账号锁定（`sudo usermod -L 用户名`，第 5 章），每个人用自己的账号。

!!! warning "考点"
    防火墙的作用和默认策略；ufw 的 `allow`、`deny`、`delete`、`status`、`enable`；规则从上往下匹配；先放行 SSH 再启用防火墙；`who`、`last` 查看登录情况，`/var/log/auth.log` 记录认证信息。

## 9.9 用 Nginx 发布 AI 应用 { #99 }

### 9.9.1 为什么要“反向代理” { #991 }

第 7 章的情感分析应用只监听 `127.0.0.1:8000`，外面访问不了；防火墙也只开了 80 端口。现在要让用户在浏览器里打开 `http://203.0.113.10` 就能用它，办法是让 Nginx 当**反向代理**。

[**反向代理**](../../appendix/glossary.md#g-反向代理 "站在应用前面接收用户请求、再转给后面应用的服务器，用户只和它打交道"){ .term }就像公司的前台：访客（浏览器）只和前台（Nginx）打交道，前台把事情转给里面对应的同事（应用），再把结果交给访客。访客不需要知道里面有几个同事、坐在哪里。

```mermaid
flowchart LR
    B["用户的浏览器<br/>http://203.0.113.10"] -->|"80 端口<br/>防火墙放行"| N["Nginx<br/>0.0.0.0:80"]
    N -->|"proxy_pass<br/>只在本机内部"| G["gunicorn 情感分析应用<br/>127.0.0.1:8000"]
```

这样做的好处：应用不直接暴露在网上；Nginx 处理网页访问又快又稳，还能记录访问日志、配置 HTTPS；以后组里有多个应用，都可以通过同一个 Nginx 按网址分发。实际工作中，Python、Java 写的网站几乎都是这样部署的。

### 9.9.2 写配置文件 { #992 }

Ubuntu 的 Nginx 把每个网站的配置放在 `/etc/nginx/sites-available/`（可用的网站），再在 `/etc/nginx/sites-enabled/`（启用的网站）里建一个软链接（第 3 章）表示启用。新建 `/etc/nginx/sites-available/xinghuo`（随书源码 `labs/ch09/xinghuo.nginx`）：

```nginx
server {
    listen 80;
    server_name _;

    access_log /var/log/nginx/xinghuo.access.log;
    error_log  /var/log/nginx/xinghuo.error.log;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

逐行解释：

| 配置 | 含义 |
|---|---|
| `server { … }` | 一个网站的配置，大括号里是它的全部设置 |
| `listen 80;` | 在 80 端口接收访问 |
| `server_name _;` | 网站的域名；`_` 表示“不管用什么名字访问都由我处理”。有域名时写域名，如 `server_name ai.example.edu.cn;` |
| `access_log`、`error_log` | 这个网站单独的访问日志和错误日志，方便排查 |
| `location / { … }` | 网址以 `/` 开头的请求（也就是所有请求）按大括号里的方式处理 |
| `proxy_pass http://127.0.0.1:8000;` | **核心一行**：把请求转给本机 8000 端口上的应用<sup class="cite">[[6]](#ref9-6)</sup> |
| `proxy_set_header Host $host;` | 把浏览器访问时用的地址原样告诉应用 |
| `proxy_set_header X-Real-IP $remote_addr;` 和 `X-Forwarded-For` | 把用户的真实 IP 告诉应用；不加的话，应用看到的访客全是 127.0.0.1（Nginx 自己） |

Nginx 配置的规矩：**每条设置以分号 `;` 结尾**，大括号成对出现，`#` 开头是注释。

### 9.9.3 启用并测试 { #993 }

```text
xiaoxu@xinghuo:~$ curl -s http://127.0.0.1:8000/health
{"model":"v2","pid":2749,"status":"ok"}
xiaoxu@xinghuo:~$ sudo cp /tmp/xinghuo /etc/nginx/sites-available/xinghuo
xiaoxu@xinghuo:~$ sudo ln -s /etc/nginx/sites-available/xinghuo /etc/nginx/sites-enabled/
xiaoxu@xinghuo:~$ sudo rm /etc/nginx/sites-enabled/default
xiaoxu@xinghuo:~$ ls -l /etc/nginx/sites-enabled/
total 0
lrwxrwxrwx 1 root root 34 Nov  1 15:30 xinghuo -> /etc/nginx/sites-available/xinghuo
xiaoxu@xinghuo:~$ sudo nginx -t
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
xiaoxu@xinghuo:~$ sudo systemctl reload nginx
```

步骤是：① 先确认应用本身是好的（`/health` 是应用的健康检查网址，第 7 章）；② 复制配置文件（小许先在自己电脑上写好，用 `scp` 传到了服务器的 `/tmp`）；③ 建软链接启用新网站；④ 删掉默认网站的**链接**（只删链接，`sites-available/default` 原文件还在，想恢复再链接回来）；⑤ `nginx -t` 检查配置；⑥ `reload` 让 Nginx 重新读配置，不中断正在进行的访问。

在小许的电脑上测试（浏览器打开 `http://203.0.113.10` 也一样）：

```text
xiaoxu@laptop:~$ curl -s http://203.0.113.10/health
{"model":"v2","pid":2750,"status":"ok"}
xiaoxu@laptop:~$ curl -s -X POST -H "Content-Type: application/json" -d '{"text":"这个耳机音质很好"}' http://203.0.113.10/api/predict
{"label":"positive","model":"v2","score":2,"text":"这个耳机音质很好"}
xiaoxu@laptop:~$ curl -I http://203.0.113.10/
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)
Date: Sun, 01 Nov 2026 07:30:27 GMT
Content-Type: text/html; charset=utf-8
Content-Length: 989
……
```

从外面通过 80 端口访问，Nginx 转给了应用：健康检查正常，情感分析接口把“这个耳机音质很好”判断为 `positive`（好评）。响应头里 `Server: nginx` 说明是 Nginx 在回应，内容却来自后面的应用。情感分析应用正式上线了！

### 9.9.4 两种常见错误 { #994 }

**错误一：502 Bad Gateway。** 如果后面的应用停了，Nginx 还在，用户会看到：

```text
xiaoxu@xinghuo:~$ sudo systemctl stop xinghuo
```

```text
xiaoxu@laptop:~$ curl -s http://203.0.113.10/health
<html>
<head><title>502 Bad Gateway</title></head>
<body>
<center><h1>502 Bad Gateway</h1></center>
<hr><center>nginx/1.24.0 (Ubuntu)</center>
</body>
</html>
```

502 的意思是“前台在，但里面的同事没人接”。看 Nginx 的错误日志能确认原因：

```text
xiaoxu@xinghuo:~$ sudo tail -1 /var/log/nginx/xinghuo.error.log
2026/11/01 15:30:40 [error] 5546#5546: *12 connect() failed (111: Connection refused) while connecting to upstream, client: 203.0.113.100, server: _, request: "GET /health HTTP/1.1", upstream: "http://127.0.0.1:8000/health", host: "203.0.113.10"
```

`connect() failed (111: Connection refused) while connecting to upstream`：连接上游（upstream，就是后面的应用 `127.0.0.1:8000`）被拒绝。`sudo systemctl start xinghuo` 启动应用就好了。遇到 502，先查 `systemctl status xinghuo` 和 `ss -tlnp | grep 8000`。

**错误二：配置写错。** 小许改配置时漏了 `proxy_pass` 那行末尾的分号：

```text
xiaoxu@xinghuo:~$ sudo nginx -t
2026/11/01 15:30:45 [emerg] 5568#5568: invalid number of arguments in "proxy_pass" directive in /etc/nginx/sites-enabled/xinghuo:12
nginx: configuration file /etc/nginx/nginx.conf test failed
```

报错说 `proxy_pass` 的参数个数不对，位置在第 12 行。缺了分号，Nginx 把下一行也当成了 `proxy_pass` 的参数。**每次改完配置都先 `nginx -t`，通过了再 `reload`**；不检查直接 `restart`，配置有错时 Nginx 会启动失败，整个网站都打不开。

最后看一眼访问日志，每次访问一行，第一列就是访客的 IP：

```text
xiaoxu@xinghuo:~$ sudo tail -3 /var/log/nginx/xinghuo.access.log
203.0.113.100 - - [01/Nov/2026:15:30:27 +0800] "HEAD / HTTP/1.1" 200 0 "-" "curl/8.5.0"
203.0.113.100 - - [01/Nov/2026:15:30:40 +0800] "GET /health HTTP/1.1" 502 166 "-" "curl/8.5.0"
203.0.113.100 - - [01/Nov/2026:15:30:52 +0800] "GET /health HTTP/1.1" 200 40 "-" "curl/8.5.0"
```

格式和第 4 章分析过的 `access.log` 一样：时间、请求、状态码（200 成功、502 网关错误）、大小、客户端。第 4 章的 `awk`、`sort`、`uniq -c` 统计方法可以直接用在这里。

!!! warning "考点"
    反向代理的作用；Nginx 配置中 `listen`、`server_name`、`location`、`proxy_pass` 的含义，每条指令以分号结尾；`nginx -t` 检查配置，`systemctl reload nginx` 重新加载；502 Bad Gateway 表示后端应用没有响应。

## 9.10 本章常见问题对照 { #910 }

| 现象 | 原因 | 解决 |
|---|---|---|
| `ping: xxx: Name or service not known` | 名字翻译不出来：拼错了、DNS 不通，或自己起的名字没写进 hosts | 先 `ping` 一个 IP 地址确认网络通，再用 `resolvectl query` 查名字；自己的服务器写进 `/etc/hosts` |
| `ping` 不通，但网页能打开 | 对方或中间的网络屏蔽了 ping | 用 `curl -I` 测试，不要只凭 ping 下结论 |
| `curl: (7) … Couldn't connect to server`，几乎立即报错 | 能到达对方，但那个端口没有程序在监听 | 在服务器上 `sudo ss -tlnp` 看服务是否在运行、端口对不对，监听的是不是 `127.0.0.1` |
| `curl: (28) …` 或 `ssh: connect to host … port 22: Connection timed out`，等很久才报错 | 被防火墙丢弃，或地址写错 | 服务器上 `sudo ufw status` 看是否放行；云服务器还要检查控制台的“安全组” |
| `netplan apply` 报 `Invalid YAML: inconsistent indentation` | YAML 缩进不对，或用了 Tab | 按报错的行号、列号对齐，只用空格 |
| `Permission denied (publickey).` | 服务器只接受密钥，而你的公钥不在 `authorized_keys` 里（或用错了私钥） | 确认 `ssh-copy-id` 成功；检查服务器上 `~/.ssh` 权限为 700、`authorized_keys` 为 600 |
| `Permission denied, please try again.`（要求输密码时） | 密码错了，或该用户禁止远程登录（如 root） | 检查用户名和密码；root 请用普通用户登录后 `sudo` |
| `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!` | 服务器的主机密钥变了：重装了系统，或有人冒充 | 先向管理员确认；确认是重装后运行提示里的 `ssh-keygen -R 地址` 删除旧记录 |
| 改了 `PasswordAuthentication no`，密码还能登录 | `sshd_config.d/` 下的文件先设置了 `yes`，或改完没重启 | `sudo sshd -T` 看实际生效的值；`grep -r` 找到并修改，`sudo systemctl restart ssh` |
| 启用 ufw 后 SSH 断开、再也连不上 | 启用前没有放行 22 端口 | 去机房或用云控制台登录，`sudo ufw allow OpenSSH` |
| 浏览器显示 `502 Bad Gateway` | Nginx 正常，后面的应用没运行 | `systemctl status xinghuo`，看 `/var/log/nginx/xinghuo.error.log` |
| `nginx -t` 报 `invalid number of arguments` 或 `unexpected "}"` | 少了分号或大括号不成对 | 按报错的行号检查 |
| 浏览器看到的还是 Nginx 欢迎页 | 默认网站 `default` 还在启用，或改完没 `reload` | 删除 `sites-enabled/default` 链接，`nginx -t` 后 `reload` |

## 9.11 AI 与 Linux：用 SSH 端口转发打开服务器上的 Jupyter { #9-11 }

做 AI 的同学常用 **Jupyter**（一种在浏览器里写 Python、边写边看结果的工具）。模型要在有 GPU 的服务器上跑，可浏览器在自己电脑上，怎么办？把 Jupyter 的 8888 端口在防火墙上开放出去很危险（谁都能来用你的服务器跑代码）。正确的做法是 **SSH 端口转发**：让 SSH 在加密通道里帮你“搬运”8888 端口。

登录时加上 `-L`（local，本地转发）：

```text
xiaoxu@laptop:~$ ssh -L 8888:127.0.0.1:8888 xinghuo
……
xiaoxu@xinghuo:~$ source ~/jvenv/bin/activate
(jvenv) xiaoxu@xinghuo:~$ jupyter lab --no-browser --port 8888
……
[I 2026-11-01 15:42:33.006 ServerApp] Serving notebooks from local directory: /home/xiaoxu
[I 2026-11-01 15:42:33.008 ServerApp] Jupyter Server 2.21.1 is running at:
[I 2026-11-01 15:42:33.009 ServerApp] http://localhost:8888/lab?token=54a52932cb25780a566c7d961234800a6fd8d4daf386f88e
[I 2026-11-01 15:42:33.012 ServerApp]     http://127.0.0.1:8888/lab?token=54a52932cb25780a566c7d961234800a6fd8d4daf386f88e
[I 2026-11-01 15:42:33.013 ServerApp] Use Control-C to stop this server and shut down all kernels (twice to skip confirmation).
……
```

`-L 8888:127.0.0.1:8888` 读作：“把**我电脑上**的 8888 端口，接到**服务器看来的** `127.0.0.1:8888`”。Jupyter 在服务器上只监听本机（不用开防火墙），`--no-browser` 表示服务器上不打开浏览器。现在在自己电脑的浏览器里打开输出中的 `http://127.0.0.1:8888/lab?token=…`（token 是一次性的访问口令，每次启动都不一样，从你自己的输出里复制），就能看到服务器上的 JupyterLab 了，代码在服务器上运行，用的是服务器的 GPU。用完在服务器上按 `Ctrl+C`，回答 `y` 关闭 Jupyter，再 `exit` 退出 SSH，转发也随之关闭。

同样的方法可以用来临时查看服务器上任何只监听本机的网页，比如 `ssh -L 8000:127.0.0.1:8000 xinghuo` 后，在自己电脑上访问 `http://127.0.0.1:8000` 就直接打开了 gunicorn 上的应用（绕过 Nginx，方便调试）。VS Code 的 Remote - SSH 扩展也会自动帮你做端口转发。

!!! tip "这里的 Jupyter 是怎么装的"
    和第 6 章一样建一个虚拟环境再用 pip 安装：`python3 -m venv ~/jvenv`，`~/jvenv/bin/pip install jupyterlab`（下载量约 100 MB，可以先按第 6 章 6.5.4 节把 pip 换成国内镜像）。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 9-1 | ★ 必做 | 20 分钟 | 配网络、查端口：查看 IP、网关、DNS，按顺序测试连通，修改主机名和 hosts，用 ss 找出 Nginx 和应用的端口 |
    | 实验 9-2 | ★ 必做 | 25 分钟 | 安全的远程登录：生成密钥、配置免密登录，用 scp、rsync 传文件，关闭密码登录，开启 ufw 只放行 22 和 80 |
    | 实验 9-3 | ☆ 选做 | 25 分钟 | 用 Nginx 发布 AI 应用：配置反向代理，让浏览器通过 80 端口访问情感分析应用，制造并排查 502 错误 |

    实验文件在随书源码 `labs/ch09/`（`50-static.yaml`、`xinghuo.nginx`）。运行结果是编者在 Ubuntu 24.04 虚拟机上实际运行得到的，IP 地址、PID、时间以你的环境为准。

### 实验 9-1 ★ 配网络、查端口 { #9-1 }

**实验目的**

1. 会用 `ip`、`resolvectl` 查看本机的 IP、网关和 DNS；
2. 会按“本机、网关、DNS、服务”的顺序测试网络；
3. 会改主机名、编辑 hosts，会用 `ss -tlnp` 找出端口和进程。

**实验环境**：Ubuntu 24.04（WSL、虚拟机、云服务器均可）；第 6、7 章装好的 Nginx 和 `xinghuo` 服务（没有的话，`ss` 一步只看 SSH 或 Nginx 即可）。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：

1. **看地址。** 运行 `ip -br addr`、`ip route`、`resolvectl dns`，在记录表里填写网卡名、IP 地址、默认网关、DNS 服务器。
2. **一层层测试。**

    ```bash
    ping -c 4 网关地址          # ← 改这里：上一步查到的默认网关
    resolvectl query www.ubuntu.com
    curl -I https://www.ubuntu.com
    ```

    记录 ping 的丢包率和平均时间、`www.ubuntu.com` 对应的一个 IP、`curl` 返回的第一行。
3. **主机名和 hosts。** `hostnamectl` 查看主机名；`sudo hostnamectl set-hostname 你的姓名拼音-lab`，再 `hostname` 确认；在 `/etc/hosts` 末尾加一行 `127.0.0.1  myapp.local`，然后 `ping -c 2 myapp.local`。
4. **查端口。** `sudo ss -tlnp`，找出 sshd、nginx、gunicorn 各监听哪个地址和端口。

第二档 · 改一改：

1. 在自己的主目录运行 `python3 -m http.server 8001`（会占住终端），另开一个终端用 `ss -tln | grep 8001` 查看它监听的地址，再 `curl -I http://127.0.0.1:8001`。按 `Ctrl+C` 停止。
2. 改成 `python3 -m http.server 8001 --bind 127.0.0.1` 再启动，看 `ss` 中的地址有什么不同。说说两种情况下，别的电脑能不能访问它。
3. 故意 `curl -I http://127.0.0.1:8002`（没有程序监听的端口）和 `curl -I https://www.not-exist-abc123.cn`，记录两种报错，对照 9.2.3 节说出分别卡在哪一层。

第三档 · 挑战（选做，**只在虚拟机上做**）：按 9.4.3 节，先备份 `/etc/netplan/` 下的文件，把当前的 IP、网关、DNS 写成固定 IP 配置，用 `sudo netplan try` 应用并确认，用 `ip addr` 检查 `dynamic` 是否消失。做完后用备份恢复原配置，再 `sudo netplan apply`。WSL 的网络由 Windows 管理，云服务器的地址由云平台分配，这两种环境不要做这一档。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 网卡名、IP 地址（含前缀长度） | |
| 默认网关、DNS 服务器 | |
| ping 网关：丢包率、平均时间 | |
| `www.ubuntu.com` 的一个 IP、`curl` 返回的第一行 | |
| sshd、nginx、gunicorn 监听的地址和端口 | |
| `http.server` 两种启动方式的监听地址 | |
| 两种 `curl` 报错及原因 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| WSL 里 `ip addr` 的地址每次开机都变 | WSL 的网络由 Windows 自动分配 | 正常现象；在 Windows 里用 `localhost` 访问 WSL 里的服务即可 |
| `ping` 网关不通，但能上网 | 网关设备屏蔽了 ping | 用 `curl` 测试 |
| `ss -tlnp` 的 Process 列是空的 | 没加 `sudo` | `sudo ss -tlnp` |
| `python3 -m http.server` 报 `Address already in use` | 8001 已被占用 | 换一个端口，或用 `ss -tlnp` 找到占用者 |

**思考与练习**

1. 为什么情感分析应用只监听 `127.0.0.1`，而不是 `0.0.0.0`？
2. 修改 `/etc/hosts` 只对哪台电脑有效？它和 DNS 有什么区别？

**实验报告要求**：提交记录表，附 `ip -br addr`、`ip route` 和 `sudo ss -tlnp` 的截图。做完后把主机名改回原来的名字，删除 hosts 里添加的行。

### 实验 9-2 ★ 安全的远程登录 { #9-2 }

**实验目的**

1. 会用 `ssh` 登录服务器，理解首次连接的指纹提示；
2. 会用 `ssh-keygen`、`ssh-copy-id` 配置密钥登录，会写 `~/.ssh/config`；
3. 会用 `scp`、`rsync` 传文件；
4. 会关闭密码登录，会用 ufw 只放行需要的端口。

**实验环境**：两条路线任选其一。

- **路线 A（推荐）**：自己的电脑（Windows 用 PowerShell 或 WSL，macOS 用终端）连接一台虚拟机或云服务器上的 Ubuntu 24.04。
- **路线 B（只有 WSL）**：在 WSL 里先 `sudo apt install openssh-server`，然后“自己连自己”，下面的服务器地址一律写 `localhost`。路线 B 不做第 6 步的防火墙（Windows 防火墙在 WSL 外面，效果看不出来），改用虚拟机或在课堂上用老师提供的服务器体验。

**实验数据**：自己电脑上新建 `~/reviews` 目录，里面放两三个小文本文件。

**实验步骤**

第一档 · 跑通：

1. **密码登录。** `ssh 用户名@服务器地址`（`← 改这里`），第一次连接输入 `yes` 接受指纹，再输入密码。登录后运行 `who` 和 `last -n 3`，然后 `exit`。
2. **生成密钥。** 在**自己的电脑**上 `ssh-keygen -t ed25519 -C "你的名字@电脑名"`，三次回车；`ls -l ~/.ssh` 查看生成的文件和权限。
3. **上传公钥。** `ssh-copy-id 用户名@服务器地址`（Windows PowerShell 用 9.5.2 节的 `type … | ssh …` 命令），输入最后一次密码；再 `ssh 用户名@服务器地址`，确认不再要密码。
4. **起简称。** 在自己电脑的 `~/.ssh/config` 写上 `Host`、`HostName`、`User` 三行，`ssh 简称 hostname` 测试。
5. **传文件。**

    ```bash
    scp ~/reviews/某个文件 简称:~/
    scp 简称:/etc/hostname ./server-hostname.txt
    rsync -av ~/reviews/ 简称:~/reviews/
    ```

    在 `~/reviews` 里新建一个文件，再运行一次 `rsync`，看这次传了哪些文件。
6. **开防火墙**（路线 A）。登录服务器，**先** `sudo ufw allow OpenSSH`、`sudo ufw allow 80/tcp`，**再** `sudo ufw enable`，`sudo ufw status verbose` 查看。保持这个窗口不关，另开一个窗口 `ssh 简称` 确认还能登录。

第二档 · 改一改：

1. 按 9.5.4 节关闭密码登录：改 `/etc/ssh/sshd_config`（以及 `sshd_config.d/` 下设置了 `PasswordAuthentication yes` 的文件），用 `sudo sshd -T` 确认，`sudo sshd -t && sudo systemctl restart ssh`。**保留原窗口**，另开窗口测试：`ssh 简称` 能登录，`ssh -o PubkeyAuthentication=no 用户名@地址` 被拒绝。记录被拒绝时的提示。
2. 用 `sudo grep -E "Accepted|Invalid user" /var/log/auth.log | tail` 找到你自己用密钥登录成功的记录，抄下其中的密钥指纹，和第 2 步 `ssh-keygen` 显示的指纹对比。

第三档 · 挑战（选做）：在服务器上运行 `python3 -m http.server 8001 --bind 127.0.0.1`，然后在自己电脑上用 `ssh -L 9000:127.0.0.1:8001 简称` 建立端口转发，在自己电脑的浏览器里打开 `http://127.0.0.1:9000`。想一想：为什么不用在防火墙上开放 8001 也能访问？

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 首次连接时显示的指纹（前 10 个字符） | |
| 私钥、公钥的文件名和权限 | |
| `ssh-copy-id` 显示的 `Number of key(s) added` | |
| 第二次 `rsync` 传输的文件 | |
| `ufw status verbose` 的 Default 一行 | |
| 关闭密码登录后，不用密钥时的提示 | |
| auth.log 中的密钥指纹和 ssh-keygen 的是否一致 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `ssh: connect to host localhost port 22: Connection refused` | 服务器（WSL）上没装或没启动 sshd | `sudo apt install openssh-server`，`sudo systemctl status ssh` |
| `ssh-copy-id` 后仍然要输密码 | 服务器上 `~/.ssh` 或 `authorized_keys` 权限太宽，sshd 不信任它 | 服务器上 `chmod 700 ~/.ssh`、`chmod 600 ~/.ssh/authorized_keys` |
| `Bad owner or permissions on /home/…/.ssh/config` | config 文件权限太宽 | `chmod 600 ~/.ssh/config` |
| `scp` 后在服务器上找不到文件 | 少了冒号，文件被复制到了本地 | 检查命令里是否有 `服务器:路径` |
| 云服务器开了 ufw 后 80 端口仍然访问不了 | 云平台还有一层“安全组” | 到云控制台的安全组里放行 80 端口 |

**思考与练习**

1. 公钥泄露了危险吗？私钥泄露了呢？为什么？
2. 为什么启用 ufw 之前一定要先放行 OpenSSH？

**实验报告要求**：提交记录表，附 `ssh-copy-id` 成功的截图、免密登录成功的截图、`sudo ufw status verbose` 的截图。**不要**在报告里粘贴私钥的内容。

### 实验 9-3 ☆ 用 Nginx 发布 AI 应用 { #9-3 }

**实验目的**

1. 理解反向代理的作用，会写 Nginx 反向代理配置；
2. 会用 `nginx -t` 检查配置，用 `reload` 生效；
3. 会根据 502 错误和 Nginx 日志定位问题。

**实验环境**：Ubuntu 24.04；第 6 章装好的 Nginx，第 7 章做好的 `xinghuo` 服务（`systemctl status xinghuo` 显示 `active (running)`，监听 `127.0.0.1:8000`）。

**实验数据**：随书源码 `labs/ch09/xinghuo.nginx`。

**实验步骤**

第一档 · 跑通：

1. **确认应用正常。** `curl -s http://127.0.0.1:8000/health`，应返回 `{"model":…,"status":"ok"}`。
2. **放配置并启用。**

    ```bash
    sudo cp xinghuo.nginx /etc/nginx/sites-available/xinghuo
    sudo ln -s /etc/nginx/sites-available/xinghuo /etc/nginx/sites-enabled/
    sudo rm /etc/nginx/sites-enabled/default
    sudo nginx -t
    sudo systemctl reload nginx
    ```

3. **测试。** `curl -s http://127.0.0.1/health`（注意没有 `:8000`，走的是 80 端口）；用浏览器打开服务器地址（WSL 在 Windows 浏览器里打开 `http://localhost`），输入一句评论，看分析结果。
4. **看日志。** `sudo tail -5 /var/log/nginx/xinghuo.access.log`，找到你刚才的访问记录。

第二档 · 改一改：

1. **制造 502。** `sudo systemctl stop xinghuo`，刷新浏览器，记录看到的页面；`sudo tail -1 /var/log/nginx/xinghuo.error.log`，找出 `upstream` 后面的地址。`sudo systemctl start xinghuo` 恢复。
2. **制造配置错误。** 用 vim 删掉配置文件里 `proxy_pass` 那行末尾的分号，运行 `sudo nginx -t`，记录报错和行号，再改回来。
3. 用第 4 章的方法统计访问日志里各状态码出现的次数：`sudo awk '{print $9}' /var/log/nginx/xinghuo.access.log | sort | uniq -c`。

第三档 · 挑战（选做）：在路线 A 的服务器上，确认防火墙只放行了 22 和 80。从自己的电脑分别访问 `http://服务器地址/health` 和 `http://服务器地址:8000/health`，记录结果，结合 9.3 节和 9.7 节解释：8000 端口为什么从外面访问不了？它被挡了几道？

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| `curl http://127.0.0.1/health` 的返回 | |
| 浏览器中输入的评论和分析结果 | |
| 访问日志中你的一条记录 | |
| 应用停止后看到的错误、error.log 中的 upstream 地址 | |
| 删掉分号后 `nginx -t` 的报错和行号 | |
| 各状态码的次数 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| 浏览器看到的还是 Welcome to nginx | default 链接没删，或没 reload | `ls -l /etc/nginx/sites-enabled/`，删掉 default 后 `reload` |
| `ln: failed to create symbolic link …: File exists` | 链接已经建过了 | 不用再建；`ls -l` 确认指向正确 |
| `nginx -t` 报 `open() "/etc/nginx/sites-enabled/xinghuo" failed` | 软链接指向的文件不存在（链接建错了路径） | 删掉坏链接，用绝对路径重新建 |
| 一直 502 | 应用没运行，或端口不是 8000 | `systemctl status xinghuo`，`sudo ss -tlnp` 查 gunicorn 监听的端口 |

**思考与练习**

1. 如果组里又写了一个应用监听 `127.0.0.1:8001`，想让用户通过 `http://服务器地址/v2/` 访问它，你觉得要在 Nginx 配置里加什么？
2. 为什么改完 Nginx 配置推荐用 `reload` 而不是 `restart`？

**实验报告要求**：提交记录表，附浏览器访问应用成功的截图和 502 页面的截图。

## 本章小结

- 网络四要素：**IP 地址**（门牌号，`10.0.2.15/24`）、**网关**（小区大门，`ip route` 的 `default via`）、**DNS**（电话簿）、**端口**（房间号，22 是 SSH，80 是网页）。内网地址要靠出口设备的端口映射才能被外面访问。
- 查看：`ip -br addr`、`ip route`、`resolvectl dns`。测试按顺序：本机 IP → `ping` 网关 → `resolvectl query` 域名 → `curl -I` 服务；ping 不通不等于断网；`curl` 立即报 (7) 是端口没人监听，等很久报 (28) 是被防火墙拦了。
- `sudo ss -tlnp` 查谁在监听哪个端口；`0.0.0.0` 外面能连，`127.0.0.1` 只有本机能连。
- 配置：`hostnamectl set-hostname` 改主机名；`/etc/hosts` 是本机的小电话簿，先于 DNS；Ubuntu 用 netplan（`/etc/netplan/*.yaml`，缩进只用空格）配固定 IP，用 `netplan try` 防止把自己锁在外面；openEuler 用 `nmcli`。
- **SSH**：`ssh 用户@地址`，首次连接核对指纹（记入 `known_hosts`）；**密钥对**中公钥是锁、私钥是钥匙，`ssh-keygen` 生成、`ssh-copy-id` 把公钥放进服务器的 `authorized_keys`；`~/.ssh/config` 起简称；在 sshd 配置中设置 `PasswordAuthentication no`、`PermitRootLogin no`，用 `sshd -T` 确认、保留一个窗口再测试。
- 传文件：`scp`（像 `cp`，远程写成 `服务器:路径`）、`rsync -av`（只传变化的部分）。
- **防火墙** ufw：先 `allow OpenSSH` 再 `enable`；`allow`、`deny`、`delete`、`insert 1`、`status numbered`；规则从上往下第一条匹配的生效，默认拒绝进来的连接。openEuler 用 `firewall-cmd`（`--permanent` 加 `--reload`）。
- 安全：`who`、`last`、`/var/log/auth.log` 看登录记录；fail2ban、自动安全更新、AppArmor/SELinux、最小原则。
- **反向代理**：Nginx 监听 80，`proxy_pass` 转给 `127.0.0.1:8000` 的应用；`sites-available` 写配置、`sites-enabled` 建链接；`nginx -t` 后 `reload`；502 是后端没响应。
- `ssh -L 本地端口:127.0.0.1:远程端口` 端口转发，安全地在自己电脑上打开服务器上的 Jupyter。

```mermaid
mindmap
  root((第 9 章<br/>网络与远程))
    网络基础
      IP 地址 /24
      网关 default via
      DNS
      端口 22 80
    查看与测试
      ip addr ip route
      ping
      resolvectl query
      curl -I
      ss -tlnp
    配置
      hostnamectl
      /etc/hosts
      netplan try
      nmcli
    SSH
      指纹 known_hosts
      ssh-keygen
      ssh-copy-id
      authorized_keys
      ~/.ssh/config
      关闭密码登录
    传文件
      scp
      rsync -av
    防火墙
      ufw allow deny
      先放行 SSH
      从上往下匹配
      firewall-cmd
    安全
      who last
      auth.log
      fail2ban
    Nginx
      反向代理
      proxy_pass
      nginx -t reload
      502
    AI
      ssh -L
      Jupyter
```

**下一章预告**

到这一章为止，小许已经亲手完成了服务器上线的全部步骤：开账号、装环境、做服务、定时备份、挂硬盘、配网络、锁好门、发布应用。可是方组长说下个月还要再部署两台服务器，每台都要把这二十多条命令重新敲一遍。下一章学习 **Shell 脚本编程**：把命令写进脚本，用变量、条件判断、循环和函数让它“自己干活”，写一个系统巡检脚本，最后完成一键部署星火 AI 应用的综合项目。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref9-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref9-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第 16 章“网络”讲 ping、ssh、scp，与 9.2、9.5、9.6 节对应。</span>
- <span id="ref9-2"></span>[2] BARRETT D J, SILVERMAN R E, BYRNES R G. SSH, The Secure Shell: The Definitive Guide[M]. 2nd ed. Sebastopol: O'Reilly Media, 2005.
    <span class="ref-note">SSH 原理和用法的经典著作，密钥认证、端口转发讲得很透彻，对应 9.5、9.11 节，适合有兴趣深入的同学。</span>

**官方文档**

- <span id="ref9-3"></span>[3] Canonical. Netplan documentation[EB/OL]. [2026-11-01]. <https://netplan.readthedocs.io/en/stable/>.
    <span class="ref-note">netplan 配置文件的全部写法和 `netplan try` 的说明，对应 9.4.3 节。</span>
- <span id="ref9-4"></span>[4] OpenBSD. sshd_config(5)[EB/OL]. [2026-11-01]. <https://man.openbsd.org/sshd_config>.
    <span class="ref-note">OpenSSH 服务端每个配置项的权威说明，包括“同一设置以最先读到的为准”的规则，对应 9.5.4 节。</span>
- <span id="ref9-5"></span>[5] Ubuntu Manpage Repository. ufw(8)[EB/OL]. [2026-11-01]. <https://manpages.ubuntu.com/manpages/noble/man8/ufw.8.html>.
    <span class="ref-note">ufw 的完整用法和规则匹配顺序，对应 9.7 节。</span>
- <span id="ref9-6"></span>[6] NGINX. Module ngx_http_proxy_module[EB/OL]. [2026-11-01]. <https://nginx.org/en/docs/http/ngx_http_proxy_module.html>.
    <span class="ref-note">`proxy_pass`、`proxy_set_header` 的官方说明，对应 9.9 节。</span>
- <span id="ref9-7"></span>[7] openEuler 社区. openEuler 文档中心[EB/OL]. [2026-11-01]. <https://docs.openeuler.org/>.
    <span class="ref-note">openEuler 的 nmcli 网络配置和 firewalld 防火墙以此为准，对应本章的“openEuler 怎么做”小框。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="C" markdown>

**1.** 在 `ip route` 的输出 `default via 10.0.2.2 dev ens4` 中，`10.0.2.2` 是（　　）。

- A. 本机的 IP 地址
- B. DNS 服务器
- C. 默认网关
- D. 子网掩码

</div>

??? tip "答案与解析"
    **答案：C**

    `default via` 后面是默认网关，发往其他网段的数据都交给它。本机地址用 `ip addr` 看，DNS 用 `resolvectl dns` 看。

    考查：默认路由 · 认知层次：理解 · [回看 9.1.3](#913)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**2.** SSH 服务默认使用的端口是（　　）。

- A. 21
- B. 22
- C. 80
- D. 443

</div>

??? tip "答案与解析"
    **答案：B**

    SSH 用 22，HTTP 网页用 80，HTTPS 用 443（21 是老的 FTP 文件传输服务）。

    考查：常用端口 · 认知层次：记忆 · [回看 9.1.1](#911)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**3.** 想查看服务器上哪个进程在监听 80 端口，应该使用（　　）。

- A. `ip addr`
- B. `ping -c 4 localhost`
- C. `ip route`
- D. `sudo ss -tlnp`

</div>

??? tip "答案与解析"
    **答案：D**

    `ss -tlnp` 列出正在监听的 TCP 端口，`-p` 显示进程（看别人的进程要 `sudo`），可以再接 `grep :80`。

    考查：ss · 认知层次：应用 · [回看 9.3](#93)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**4.** `ss` 输出中某服务的监听地址是 `127.0.0.1:8000`，说明（　　）。

- A. 只有服务器本机能访问它，外面的电脑连不上
- B. 任何电脑都能访问它
- C. 它使用的是 IPv6
- D. 防火墙已经放行了 8000 端口

</div>

??? tip "答案与解析"
    **答案：A**

    `127.0.0.1` 是本机回环地址，只接受本机发起的连接；`0.0.0.0` 才表示所有网卡都接受连接。监听地址和防火墙是两回事。

    考查：监听地址 · 认知层次：理解 · [回看 9.3](#93)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**5.** 在 Ubuntu 24.04 上用 netplan 修改了固定 IP，远程操作时最稳妥的生效方式是（　　）。

- A. `sudo reboot`
- B. `sudo netplan apply`
- C. `sudo netplan try`
- D. 直接编辑 `/etc/resolv.conf`

</div>

??? tip "答案与解析"
    **答案：C**

    `netplan try` 应用后倒计时，按回车才确认；配错导致连接断开时，时间一到会自动恢复原配置。`/etc/resolv.conf` 由系统自动生成，不应手工修改。

    考查：netplan · 认知层次：应用 · [回看 9.4.3](#943)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**6.** 用 `ssh-keygen -t ed25519` 生成密钥后，应该放到服务器上的是（　　）。

- A. `~/.ssh/id_ed25519`
- B. `~/.ssh/id_ed25519.pub`
- C. `~/.ssh/known_hosts`
- D. `/etc/ssh/sshd_config`

</div>

??? tip "答案与解析"
    **答案：B**

    `.pub` 是公钥（锁），放到服务器的 `~/.ssh/authorized_keys` 里；不带 `.pub` 的是私钥（钥匙），只能留在自己电脑上。

    考查：密钥对 · 认知层次：理解 · [回看 9.5.2](#952)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**7.** 把本地文件 `a.csv` 上传到服务器 xinghuo 的 `/tmp` 目录，正确的命令是（　　）。

- A. `scp a.csv xiaoxu@xinghuo:/tmp/`
- B. `scp xiaoxu@xinghuo:/tmp/ a.csv`
- C. `cp a.csv xiaoxu@xinghuo:/tmp/`
- D. `scp a.csv xiaoxu@xinghuo /tmp/`

</div>

??? tip "答案与解析"
    **答案：A**

    `scp 源 目标`，远程位置写成 `用户@主机:路径`。B 方向反了；C 的 `cp` 不能远程复制；D 少了冒号，会被当成本地复制。

    考查：scp · 认知层次：应用 · [回看 9.6.1](#961)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**8.** 远程登录的服务器上要启用 ufw，第一步应该（　　）。

- A. `sudo ufw enable`
- B. `sudo ufw deny 22`
- C. `sudo ufw default allow incoming`
- D. `sudo ufw allow OpenSSH`

</div>

??? tip "答案与解析"
    **答案：D**

    ufw 启用后默认拒绝进来的连接，必须先放行 SSH，否则当前连接会断开、再也连不上。

    考查：ufw · 认知层次：应用 · [回看 9.7.1](#971)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**9.** 用户访问网站时看到 `502 Bad Gateway`，最可能的原因是（　　）。

- A. 服务器断网了
- B. 用户输错了网址
- C. Nginx 正常，但它后面的应用没有运行
- D. 防火墙没有放行 80 端口

</div>

??? tip "答案与解析"
    **答案：C**

    能看到 Nginx 返回的 502 页面，说明网络和 80 端口都是通的；502 表示 Nginx 连不上上游（后端应用），应检查应用服务和 Nginx 的 error.log。

    考查：反向代理排错 · 认知层次：分析 · [回看 9.9.4](#994)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** 关于 SSH 密钥登录，下列说法正确的有（　　）。

- A. 公钥可以放到多台服务器上
- B. 私钥泄露后，应删除各服务器 `authorized_keys` 中对应的公钥
- C. 登录时私钥会通过网络加密后发送给服务器核对
- D. 公钥保存在服务器的 `~/.ssh/authorized_keys` 中

</div>

??? tip "答案与解析"
    **答案：ABD**

    登录时服务器出随机题，客户端用私钥签名后只发回签名，私钥从不在网络上传输，所以 C 错误。

    考查：密钥登录原理 · 认知层次：理解 · [回看 9.5.2](#952)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**11.** 服务器“上不了网”，下列排查做法合理的有（　　）。

- A. 用 `ip -br addr` 看本机有没有 IP 地址
- B. ping 外网不通，就断定网络断了
- C. 用 `ping` 测试网关，用 `resolvectl query` 测试 DNS
- D. 用 `curl -I` 测试能否访问目标网站

</div>

??? tip "答案与解析"
    **答案：ACD**

    很多网络屏蔽 ping，ping 不通还要用 `curl` 确认，所以 B 不合理。排查顺序：本机 IP → 网关 → DNS → 服务。

    考查：网络排查 · 认知层次：应用 · [回看 9.2](#92)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BC" markdown>

**12.** 要禁止密码登录和 root 远程登录，需要（　　）。

- A. 删除 root 用户
- B. 在 sshd 配置中设置 `PasswordAuthentication no` 和 `PermitRootLogin no`
- C. 修改后重启 ssh 服务，并在另一个窗口测试
- D. 修改自己电脑上的 `~/.ssh/config`

</div>

??? tip "答案与解析"
    **答案：BC**

    这是服务器端 sshd 的设置，与客户端的 `~/.ssh/config` 无关；root 用户不能删除。还要注意 `sshd_config.d/` 下的文件可能先设置了同一项，用 `sudo sshd -T` 确认实际生效的值。

    考查：sshd 加固 · 认知层次：应用 · [回看 9.5.4](#954)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABC" markdown>

**13.** 关于 Nginx 反向代理配置，下列说法正确的有（　　）。

- A. `proxy_pass http://127.0.0.1:8000;` 把请求转给本机 8000 端口的应用
- B. 每条指令以分号结尾
- C. 修改后先用 `sudo nginx -t` 检查，再 `reload`
- D. 配置好反向代理后，必须在防火墙上放行 8000 端口

</div>

??? tip "答案与解析"
    **答案：ABC**

    Nginx 和应用在同一台服务器上，通过 `127.0.0.1` 在本机内部转发，外面只需要访问 80 端口，8000 端口不需要（也不应该）对外开放。

    考查：Nginx 配置 · 认知层次：理解 · [回看 9.9](#99)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** 第一次 SSH 连接服务器时出现指纹提示，说明服务器被黑客攻击了。

</div>

??? tip "答案与解析"
    **答案：×**

    第一次连接时本机还没有记录这台服务器的指纹，出现提示是正常的；以前连过、后来指纹变了，才会出现 `REMOTE HOST IDENTIFICATION HAS CHANGED` 警告，需要警惕。

    考查：主机指纹 · 认知层次：理解 · [回看 9.5.1](#951)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** 计算机解析主机名时，会先查本机的 `/etc/hosts`，再询问 DNS 服务器。

</div>

??? tip "答案与解析"
    **答案：√**

    所以在 hosts 里写一行就能让自己起的名字生效，但只对这一台电脑有效。

    考查：hosts · 认知层次：记忆 · [回看 9.4.2](#942)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** ufw 中后添加的规则优先级更高，所以 `sudo ufw deny from 203.0.113.66` 一定能封住这个地址的 SSH 连接。

</div>

??? tip "答案与解析"
    **答案：×**

    ufw 从上往下匹配，第一条对上的生效。新规则默认加在最后，排在 `OpenSSH ALLOW` 后面就不起作用，要用 `sudo ufw insert 1 deny from 203.0.113.66` 插到最前面。

    考查：规则顺序 · 认知层次：分析 · [回看 9.7.3](#973)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** `rsync -av` 再次同步同一个目录时，只会传输新增或修改过的文件。

</div>

??? tip "答案与解析"
    **答案：√**

    rsync 先比较两边的文件，只传有变化的部分，所以适合大目录的反复同步和备份。

    考查：rsync · 认知层次：理解 · [回看 9.6.2](#962)
    { .quiz-meta }

**四、简答题**

**18.** 小周说：“我在服务器上用 `python3 -m http.server 8001` 开了服务，`ss` 也显示在监听，可宿舍的同学就是打不开。”请分析可能的原因，并写出排查和解决的命令。

??? tip "答案与解析"
    **参考答案：** ① 先在服务器上 `ss -tln | grep 8001` 看监听地址：如果是 `127.0.0.1:8001`，只有本机能访问，要去掉 `--bind 127.0.0.1` 或改成 `0.0.0.0`。② 如果监听的是 `0.0.0.0:8001`，再看防火墙：`sudo ufw status`，没有放行 8001 时外面的连接会被丢弃，同学那边表现为等很久后超时；临时放行 `sudo ufw allow 8001/tcp`，用完 `sudo ufw delete allow 8001/tcp`。③ 云服务器还要在控制台的安全组里放行 8001；学校机房的服务器要看出口设备是否映射了 8001（网络中心只映射了 22 和 80）。④ 在同学电脑上用 `curl -I http://服务器地址:8001` 验证。更好的做法是不开新端口，用 SSH 端口转发或通过 Nginx 发布。

    考查：端口与防火墙排查 · 认知层次：分析 · [回看 9.7.2](#972)
    { .quiz-meta }

**19.** 请写出把一台新服务器从“密码登录”改为“只允许密钥登录”的完整步骤（每步写出命令或要修改的配置），并说明怎样避免把自己锁在门外。

??? tip "答案与解析"
    **参考答案：** ① 在自己的电脑上生成密钥：`ssh-keygen -t ed25519`；② 上传公钥：`ssh-copy-id 用户@服务器`；③ `ssh 用户@服务器` 确认不输密码也能登录；④ 在服务器上编辑 `/etc/ssh/sshd_config`，设置 `PasswordAuthentication no`、`PermitRootLogin no`，并用 `sudo grep -r PasswordAuthentication /etc/ssh/sshd_config.d/` 检查有没有文件先设置了 `yes`；⑤ `sudo sshd -T | grep -E "passwordauth|permitroot"` 确认生效值，`sudo sshd -t` 检查语法；⑥ `sudo systemctl restart ssh`。防止锁在门外：第 ③ 步确认密钥可用后再改配置；改配置时**保留一个已登录的窗口**，在新窗口测试密钥能登录、`ssh -o PubkeyAuthentication=no` 被拒绝后，才关闭原窗口；万一出错用保留的窗口或云控制台改回。

    考查：SSH 加固 · 认知层次：应用 · [回看 9.5.4](#954)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成并写出命令：① 查看本机的 IP 地址、默认网关和 DNS 服务器；② 查出 `www.ubuntu.com` 对应的一个 IP 地址；③ 列出所有正在监听的 TCP 端口及进程，找出 SSH 服务的端口；④ 在 `/etc/hosts` 中添加 `127.0.0.1 xinghuo.test`，并用 `ping` 验证；⑤ 用 ufw 放行 SSH 和 80 端口后启用防火墙，并以带编号的形式查看规则。

??? tip "答案与解析"
    **参考做法：** ① `ip -br addr`（或 `ip addr`），`ip route` 看 `default via` 后面的网关，`resolvectl dns`；② `resolvectl query www.ubuntu.com`（或 `nslookup www.ubuntu.com`）；③ `sudo ss -tlnp`，找到 sshd 所在行，一般是 `0.0.0.0:22`；④ `echo "127.0.0.1 xinghuo.test" | sudo tee -a /etc/hosts`，`ping -c 2 xinghuo.test`，回应来自 127.0.0.1；⑤ `sudo ufw allow OpenSSH`，`sudo ufw allow 80/tcp`，`sudo ufw enable`（输入 y），`sudo ufw status numbered`。WSL 中第 ⑤ 步可以照做，但外层还有 Windows 防火墙；做完后如不需要可以 `sudo ufw disable`。

    考查：网络配置综合 · 认知层次：应用 · [回看 9.1](#91)
    { .quiz-meta }
