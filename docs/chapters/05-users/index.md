---
title: 第 5 章 用户、组与权限
description: 理解 Linux 多用户机制，读懂 /etc/passwd、/etc/shadow、/etc/group，学会创建和管理用户与组，读懂并修改 rwx 权限，正确使用 sudo，了解 umask 和特殊权限
---

# 第 5 章 用户、组与权限

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 实验 1 学时（本章共 3 个实验，★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **解释**为什么 Linux 要区分 root 和普通用户，**说出** UID、GID、主组和附加组的含义（理解）；
2. **读懂** `/etc/passwd`、`/etc/shadow`、`/etc/group` 每一列的意思（理解）；
3. **会用** `useradd`、`passwd`、`usermod`、`userdel`、`groupadd`、`su` 管理用户和组（应用）；
4. **读懂** `ls -l` 中的 `rwxr-xr-x`，说出 r、w、x 对文件和目录的不同含义，**会用** `chmod`（字母法和数字法）、`chown`、`chgrp` 修改权限（应用）；
5. **正确使用** `sudo`，**解释** umask 和 SUID、SGID、粘滞位的作用，养成安全的权限习惯（应用、评价）。

!!! info "先修要求"
    学完第 2～4 章，会用 `ls -l`、`cat`、`vim`。本章的很多命令要用 `sudo` 以管理员身份运行，会提示输入**你自己的密码**（实验 1-1 安装时设置的那个）。建议在自己的 WSL 或虚拟机里做，不要在别人的服务器上练习创建和删除用户。

??? abstract "本章概念清单（8 个，点击查看定义和例子）"
    1. [UID](../../appendix/glossary.md#g-UID)
    2. [用户组](../../appendix/glossary.md#g-用户组)
    3. [主组](../../appendix/glossary.md#g-主组)
    4. [附加组](../../appendix/glossary.md#g-附加组)
    5. [sudo](../../appendix/glossary.md#g-sudo)
    6. [文件权限](../../appendix/glossary.md#g-文件权限)
    7. [umask](../../appendix/glossary.md#g-umask)
    8. [特殊权限](../../appendix/glossary.md#g-特殊权限)

## 情景导入

星火小组新来了三位同学：负责数据标注的小李、负责算法的小周、负责网页的小陈。方组长对小许说：“给他们三个在服务器上开账号。数据大家要一起用，建一个共享目录，组里每个人都能读写；但各人的代码目录，别人不能乱改。还有，别再把 root 密码到处发了，以后需要管理员权限的事，用 [sudo](../../appendix/glossary.md#g-sudo "让授权的普通用户以 root 身份执行单条命令的工具，验证的是用户自己的密码"){ .term }。”

小许想起上一章遇到的情况：`/etc` 下的文件改不了，`/root` 进不去，`cat /etc/shadow` 提示 `Permission denied`。原来这些“拒绝”都是 Linux 的权限机制在起作用。

这一章，小许要学会给组员开账号、分组，读懂 `ls -l` 第一列那串 `rwxr-xr-x`，用 `chmod` 设置权限，最后建好一个“组内共享、个人私有”的工作环境。

## 5.1 为什么要多用户 { #51 }

Linux 从一开始就是**多用户**操作系统：一台服务器可以同时有很多人登录，每个人有自己的账号、自己的家目录、自己的文件。系统通过“谁是谁”和“谁能做什么”来保护每个人的数据，也保护系统本身。

账号分三类，用 [**UID**](../../appendix/glossary.md#g-UID "用户编号，系统用它识别用户；root 为 0，普通用户从 1000 开始"){ .term }（用户编号）区分：

| 类型 | UID | 例子 | 说明 |
|---|---|---|---|
| 超级管理员 | 0 | `root` | 权限最高，可以读写任何文件、执行任何操作 |
| 系统用户 | 1～999 | `www-data`、`sshd` | 给服务程序用的，一般不能登录 |
| 普通用户 | 1000 及以上 | `xiaoxu`、`xiaoli` | 给人用的账号，Ubuntu 第一个用户的 UID 是 1000 |

root 无所不能，这恰恰是危险所在：一条写错的 `rm -rf`，普通用户最多删光自己的文件，root 却能删掉整个系统。所以运维的第一条原则是：**平时用普通用户，需要管理员权限时临时用 `sudo` 提升，用完就回到普通身份**。Ubuntu 默认甚至不给 root 设置密码，不能直接用 root 登录。

用 `id` 查看自己的身份：

```text
xiaoxu@xinghuo:~$ id
uid=1000(xiaoxu) gid=1000(xiaoxu) groups=1000(xiaoxu),27(sudo)
```

小许的 UID 是 1000，[**主组**](../../appendix/glossary.md#g-主组 "每个用户必有的一个组，记录在 /etc/passwd 第 4 字段，新建文件默认属于它"){ .term }（gid）是和他同名的 `xiaoxu` 组，他还属于 `sudo` 组——这就是他能使用 `sudo` 的原因（5.6 节）。

## 5.2 用户和组的配置文件 { #52 }

用户和组的信息都保存在 `/etc` 下的三个文本文件里。“一切皆文件”在这里又一次体现：创建用户，本质上就是往这几个文件里加一行。

### 5.2.1 `/etc/passwd`：用户信息 { #521 }

每个用户一行，用冒号分成 7 个字段：

```text
xiaoxu@xinghuo:~$ tail -3 /etc/passwd
xiaoli:x:1001:1002::/home/xiaoli:/bin/bash
xiaozhou:x:1002:1003::/home/xiaozhou:/bin/bash
xiaochen:x:1003:1004::/home/xiaochen:/bin/bash
```

| 字段 | 例子 | 含义 |
|---|---|---|
| 1 用户名 | `xiaoli` | 登录用的名字 |
| 2 密码占位 | `x` | 真正的密码在 `/etc/shadow` 里 |
| 3 UID | `1001` | 用户编号 |
| 4 GID | `1002` | 主组的编号 |
| 5 说明 | （空） | 全名、电话等备注，可以为空 |
| 6 家目录 | `/home/xiaoli` | 登录后所在的目录 |
| 7 登录 Shell | `/bin/bash` | 登录后运行的 Shell；系统用户常是 `/usr/sbin/nologin`，表示不允许登录 |

`/etc/passwd` 人人可读（权限 `-rw-r--r--`），所以早就不在这里放密码了。

### 5.2.2 `/etc/shadow`：密码 { #522 }

密码经过**加密（哈希）**后保存在 `/etc/shadow` 里，只有 root 和 shadow 组能读，普通用户直接看会被拒绝：

```text
xiaoxu@xinghuo:~$ cat /etc/shadow
cat: /etc/shadow: Permission denied
xiaoxu@xinghuo:~$ ls -l /etc/passwd /etc/shadow /etc/group
-rw-r--r-- 1 root root    608 Nov  1 10:19 /etc/group
-rw-r--r-- 1 root root   1193 Nov  1 09:53 /etc/passwd
-rw-r----- 1 root shadow  712 Nov  1 13:22 /etc/shadow
xiaoxu@xinghuo:~$ sudo tail -1 /etc/shadow
[sudo] password for xiaoxu:
xiaoxu:$y$j9T$1eVOb3BtWYTS4fu56b/v30$FcRq4GiXiQ8GOHz7lZvMLRj7lcEOcPWah7ToSZDYjJ4:20758:0:99999:7:::
```

一行 9 个字段，最重要的是前两个：用户名和加密后的密码（`$y$` 表示用 yescrypt 算法加密，从这串字符反推不出原密码）。第 3 个字段 `20758` 是上次改密码的日期（从 1970 年 1 月 1 日算起的天数），后面几个是密码有效期的设置，用 `chage -l` 可以看得更清楚（5.3.2 节）。密码字段是 `!` 或 `*` 表示这个账号被锁定或不能用密码登录。

### 5.2.3 `/etc/group`：组 { #523 }

[**用户组**](../../appendix/glossary.md#g-用户组 "用户的集合，用来给多个用户统一分配权限，用 GID 编号"){ .term }（简称组）是用户的集合，用来批量分配权限：把三位组员放进 `ai-team` 组，再让共享目录属于这个组，就不用一个一个人去设置。每个组一行，4 个字段：

```text
xiaoxu@xinghuo:~$ grep ai-team /etc/group
ai-team:x:1001:xiaoli,xiaozhou,xiaochen
```

依次是组名、密码占位、GID、组成员列表（逗号分隔）。

每个用户有一个**主组**（写在 `/etc/passwd` 第 4 个字段，新建文件默认属于这个组），还可以加入多个[**附加组**](../../appendix/glossary.md#g-附加组 "用户除主组外加入的其他组，记录在 /etc/group 的成员列表中"){ .term }（写在 `/etc/group` 的成员列表里）。Ubuntu 创建用户时会自动建一个同名的组作为主组：

```text
xiaoxu@xinghuo:~$ id xiaoli
uid=1001(xiaoli) gid=1002(xiaoli) groups=1002(xiaoli),1001(ai-team)
xiaoxu@xinghuo:~$ groups xiaoli
xiaoli : xiaoli ai-team
```

小李的主组是 `xiaoli`，附加组是 `ai-team`。

!!! warning "考点"
    `/etc/passwd` 的 7 个字段（用户名:密码占位:UID:GID:说明:家目录:Shell）、`/etc/shadow` 保存加密密码且普通用户不能读、`/etc/group` 的 4 个字段，以及 UID 0 是 root、普通用户从 1000 开始，都是高频考点。

## 5.3 管理用户和组 { #53 }

管理用户和组会修改系统文件，所以下面的命令都要在前面加 `sudo`。

### 5.3.1 创建用户和组 { #531 }

先建组，再建用户，建用户时直接把他放进组里：

```bash
sudo groupadd ai-team
sudo useradd -m -s /bin/bash -G ai-team xiaoli
sudo useradd -m -s /bin/bash -G ai-team xiaozhou
sudo useradd -m -s /bin/bash -G ai-team xiaochen
```

`useradd` 的常用选项：

| 选项 | 作用 |
|---|---|
| `-m` | 创建家目录 `/home/用户名`（Ubuntu 上**不加就没有家目录**） |
| `-s /bin/bash` | 指定登录 Shell（Ubuntu 上不加默认是 `/bin/sh`，没有 Tab 补全等功能） |
| `-G 组` | 加入附加组，多个组用逗号隔开 |
| `-g 组` | 指定主组（不写则自动建同名组） |
| `-u 编号` | 指定 UID |
| `-c "说明"` | 写入说明字段，如姓名 |

建好以后检查：

```text
xiaoxu@xinghuo:~$ ls -l /home
total 16
drwxr-x--- 2 xiaochen xiaochen 4096 Nov  1 13:22 xiaochen
drwxr-x--- 2 xiaoli   xiaoli   4096 Nov  1 13:22 xiaoli
drwxr-x--- 6 xiaoxu   xiaoxu   4096 Nov  1 13:22 xiaoxu
drwxr-x--- 2 xiaozhou xiaozhou 4096 Nov  1 13:22 xiaozhou
```

每个家目录都属于用户本人，权限 `drwxr-x---` 表示别人进不去（5.4 节会读懂它）。

!!! note "useradd 和 adduser"
    Ubuntu 还有一个 `adduser` 命令，它会一步步提问（密码、全名、电话……），自动建家目录、设置 bash，对新手更友好：`sudo adduser xiaoli`。`useradd` 则是所有发行版都有的底层命令，适合写在脚本里。openEuler 上的 `adduser` 只是 `useradd` 的别名，不会提问，但 `useradd` 默认就会建家目录、使用 bash。

### 5.3.2 设置密码 { #532 }

新用户还没有密码，不能登录。`passwd 用户名` 为别人设置密码（要 sudo），`passwd` 不带参数修改自己的密码：

```text
xiaoxu@xinghuo:~$ sudo passwd xiaoli
New password:
Retype new password:
passwd: password updated successfully
```

输入时屏幕上不显示任何字符。管理员设的是**初始密码**，应该让用户第一次登录时自己改掉。`chage -d 0` 把“上次修改密码的日期”设为 0，系统就会认为密码已过期，强制用户登录时修改：

```text
xiaoxu@xinghuo:~$ sudo chage -d 0 xiaoli
xiaoxu@xinghuo:~$ sudo chage -l xiaoli
Last password change                                    : password must be changed
Password expires                                        : password must be changed
Password inactive                                       : password must be changed
Account expires                                         : never
Minimum number of days between password change          : 0
Maximum number of days between password change          : 99999
Number of days of warning before password expires       : 7
```

### 5.3.3 切换用户：`su` { #533 }

`su - 用户名`（switch user）切换成另一个用户，要输入**那个用户**的密码。减号 `-` 表示同时切换到他的家目录和环境变量，相当于重新登录一次，建议总是带上。小许用初始密码切换成小李，看到的正是强制改密码的过程：

```text
xiaoxu@xinghuo:~$ su - xiaoli
Password:
You are required to change your password immediately (administrator enforced).
Changing password for xiaoli.
Current password:
New password:
Retype new password:
xiaoli@xinghuo:~$ whoami
xiaoli
xiaoli@xinghuo:~$ exit
logout
xiaoxu@xinghuo:~$
```

提示符变成了 `xiaoli@xinghuo`，`exit` 回到原来的用户。管理员不知道别人的密码时，可以用 `sudo su - xiaoli` 或 `sudo -iu xiaoli` 切换（要输入的是自己的密码）。

### 5.3.4 修改和删除 { #534 }

| 命令 | 作用 |
|---|---|
| `sudo usermod -aG 组 用户` | 把用户**追加**到附加组 |
| `sudo usermod -s /bin/bash 用户` | 修改登录 Shell |
| `sudo usermod -L 用户` / `-U` | 锁定 / 解锁账号（密码前加 `!`） |
| `sudo gpasswd -d 用户 组` | 把用户从组中移除 |
| `sudo userdel -r 用户` | 删除用户，`-r` 连家目录一起删除 |
| `sudo groupdel 组` | 删除组 |

小许把自己也加进 `ai-team`：

```text
xiaoxu@xinghuo:~$ sudo usermod -aG ai-team xiaoxu
xiaoxu@xinghuo:~$ id xiaoxu
uid=1000(xiaoxu) gid=1000(xiaoxu) groups=1000(xiaoxu),27(sudo),1001(ai-team)
```

注意：`id xiaoxu` 能马上看到新的组，但**小许当前的终端还不算 ai-team 的成员**，要退出重新登录（WSL 用户关掉终端重开）才生效。

!!! danger "小心：`usermod -G` 不加 `-a`"
    `-a`（append）表示“追加”。写成 `sudo usermod -G ai-team xiaoxu`，小许原来的附加组（包括 `sudo`！）会全部被**替换**成只有 `ai-team`，他从此不能再用 sudo。如果这是唯一的管理员账号，就只能进恢复模式补救。加组时一定写 `-aG`。

删除用户时，`userdel -r` 会提示邮件目录不存在，这是正常的：

```text
xiaoxu@xinghuo:~$ sudo userdel -r tmpuser
userdel: tmpuser mail spool (/var/mail/tmpuser) not found
```

## 5.4 文件权限 { #54 }

### 5.4.1 读懂 `rwxr-xr-x` { #541 }

第 2 章说过，`ls -l` 第 1 列的后 9 个字符是**权限**。它分成三组，每组三位：

```text
-  rwx  r-x  r--
│   │    │    └─ 其他人（others）
│   │    └────── 属组（group）的成员
│   └─────────── 属主（user，文件的所有者）
└─────────────── 文件类型：- 普通文件，d 目录，l 链接
```

每组的三个位置固定是 `r`、`w`、`x`，有这项权限就写字母，没有就写 `-`。把权限想象成**钥匙**：属主、属组、其他人各拿一串，每串最多三把（读、写、执行）。

`ls -l` 的第 3、4 列告诉你属主和属组是谁。例如：

```text
-rw-r----- 1 root shadow  712 Nov  1 13:22 /etc/shadow
```

属主 root 可读写（`rw-`），shadow 组的成员只能读（`r--`），其他人什么都不能做（`---`）。小许既不是 root 也不在 shadow 组，所以读不了。

### 5.4.2 r、w、x 对文件和目录的含义 { #542 }

同样的三个字母，对文件和对目录的含义不一样，这是初学者最容易混淆的地方：

| 权限 | 对文件 | 对目录 |
|---|---|---|
| r（读） | 能查看内容（`cat`、`less`） | 能列出里面有哪些文件（`ls`） |
| w（写） | 能修改内容 | 能在里面**新建、删除、改名**文件（还需要 x） |
| x（执行） | 能作为程序运行（`./deploy.sh`） | 能**进入**目录（`cd`），能访问里面的文件 |

两个重要的推论：

1. **能不能删除一个文件，看的是它所在目录的 w 权限**，而不是文件本身的权限。
2. 目录只有 r 没有 x，能看到文件名，但打不开里面的文件；只有 x 没有 r，看不到有什么文件，但知道名字就能打开。编者用一个权限为 `drwxr--r--`（744）的目录 `/tmp/d` 实验，以小李（其他人）的身份访问：

    ```text
    xiaoli@xinghuo:~$ ls /tmp/d
    a.txt
    xiaoli@xinghuo:~$ cat /tmp/d/a.txt
    cat: /tmp/d/a.txt: Permission denied
    xiaoli@xinghuo:~$ cd /tmp/d
    -bash: cd: /tmp/d: Permission denied
    ```

    把目录改成 `drwx--x--x`（711）后再试：

    ```text
    xiaoli@xinghuo:~$ ls /tmp/d
    ls: cannot open directory '/tmp/d': Permission denied
    xiaoli@xinghuo:~$ cat /tmp/d/a.txt
    hi
    ```

    （在彩色终端里，第一次的 `ls` 可能还会附带一行 `cannot access` 的提示，这是 `ls --color` 想查看文件类型却没有 x 权限造成的。）

所以目录通常 r 和 x 一起给：`r-x` 表示“能进去看”，`rwx` 表示“能进去看还能增删文件”。

### 5.4.3 系统怎样判断你有没有权限 { #543 }

当一个用户访问文件时，系统按下面的顺序检查，**找到第一个符合的身份就只看那一组权限**：

1. 是 root 吗？是就基本放行（执行文件时仍要求至少有一组 x）。
2. 是文件的属主吗？是就只看第 1 组。
3. 在文件的属组里吗？是就只看第 2 组。
4. 都不是，看第 3 组。

注意“只看那一组”：如果一个文件是 `----rwxrwx`，属主本人反而什么都不能做，哪怕别人都能读写。下面的动画可以换不同的用户和文件，看判断过程。

<iframe class="sim-frame" src="../../sims/who-can/main.html" height="680" loading="lazy" title="谁能打开这个文件"></iframe>

动画：谁能打开这个文件。选择场景、用户和操作，左边显示判断过程，`ls -l` 中实际用到的那一组会高亮；右边是终端里会看到的结果。
{ .sim-caption }

??? microvideo "思维工具微课｜chmod 777，图省事？　4 分 25 秒"

    <video class="mv-video" controls preload="none" playsinline poster="../../assets/video/l3.jpg">
      <source src="../../assets/video/l3.mp4" type="video/mp4">
    </video>

    **这一集的思维工具：先留退路。** 什么时候用：给权限、开账号、发钥匙。怎么用：只给刚好够用的。局限：会麻烦一点。

    **看完选两件做：**

    - 玩一玩：权限计算器动画。
    - 审一审 AI：看它会不会建议 777。
    - 想一想自己：清一遍手机应用权限。

    <p class="mv-note">本片配音和部分画面由 AI 生成。</p>

## 5.5 修改权限 { #55 }

### 5.5.1 `chmod` 字母法 { #551 }

`chmod`（change mode）修改权限，只有文件的属主和 root 能改。字母法的格式是“**谁 + 怎么改 + 什么权限**”：

- 谁：`u` 属主、`g` 属组、`o` 其他人、`a` 所有人（all）；
- 怎么改：`+` 加上、`-` 去掉、`=` 设为；
- 什么权限：`r`、`w`、`x` 的组合。

```text
xiaoxu@xinghuo:~/ch04$ ls -l app.conf
-rw-r--r-- 1 xiaoxu xiaoxu 246 Nov  1 10:27 app.conf
xiaoxu@xinghuo:~/ch04$ chmod u+x app.conf
xiaoxu@xinghuo:~/ch04$ ls -l app.conf
-rwxr--r-- 1 xiaoxu xiaoxu 246 Nov  1 10:27 app.conf
xiaoxu@xinghuo:~/ch04$ chmod g-w,o-r app.conf
xiaoxu@xinghuo:~/ch04$ ls -l app.conf
-rwxr----- 1 xiaoxu xiaoxu 246 Nov  1 10:27 app.conf
xiaoxu@xinghuo:~/ch04$ chmod a=r app.conf
xiaoxu@xinghuo:~/ch04$ ls -l app.conf
-r--r--r-- 1 xiaoxu xiaoxu 246 Nov  1 10:27 app.conf
```

多项修改用逗号隔开，逗号前后**不能有空格**。`g-w` 在原来就没有 w 时不会报错，什么也不改。

### 5.5.2 `chmod` 数字法 { #552 }

每种权限对应一个数字：**r = 4，w = 2，x = 1**，没有就是 0。每组三个数相加得到一位数字，三组就是三位数：

| 字母 | 计算 | 数字 |
|---|---|---|
| `rwx` | 4 + 2 + 1 | 7 |
| `rw-` | 4 + 2 + 0 | 6 |
| `r-x` | 4 + 0 + 1 | 5 |
| `r--` | 4 + 0 + 0 | 4 |
| `---` | 0 | 0 |

所以 `rwxr-xr-x` = 755，`rw-r--r--` = 644，`rw-------` = 600。反过来，看到 754 就拆成 7、5、4，写成 `rwxr-xr--`。

```text
xiaoxu@xinghuo:~/ch04$ echo "echo 部署完成" > deploy.sh
xiaoxu@xinghuo:~/ch04$ ls -l deploy.sh
-rw-rw-r-- 1 xiaoxu xiaoxu 18 Nov  1 13:22 deploy.sh
xiaoxu@xinghuo:~/ch04$ ./deploy.sh
bash: ./deploy.sh: Permission denied
xiaoxu@xinghuo:~/ch04$ chmod 755 deploy.sh
xiaoxu@xinghuo:~/ch04$ ls -l deploy.sh
-rwxr-xr-x 1 xiaoxu xiaoxu 18 Nov  1 13:22 deploy.sh
xiaoxu@xinghuo:~/ch04$ ./deploy.sh
部署完成
```

新写的脚本没有 x 权限，不能直接运行；加上 x 就可以了。常用的几个数字最好记住：

| 数字 | 字母 | 典型用途 |
|---|---|---|
| 755 | `rwxr-xr-x` | 程序、脚本、一般目录 |
| 644 | `rw-r--r--` | 一般文件、网页文件 |
| 700 | `rwx------` | 私人目录 |
| 600 | `rw-------` | 私密文件，如 SSH 私钥（第 9 章） |
| 775 / 664 | `rwxrwxr-x` / `rw-rw-r--` | 组内共享的目录 / 文件 |
| 750 / 640 | `rwxr-x---` / `rw-r-----` | 组内可读、外人不可见 |

`chmod -R` 递归修改目录及其中的全部内容，例如 `chmod -R 750 ~/code`。

!!! warning "考点"
    权限数字与字母的互相换算是闭卷考试必考的计算题：r=4、w=2、x=1，每组相加。要能写出“让属主可读写执行、属组可读执行、其他人无权限”对应的 `chmod 750 文件`，也能写出字母法 `chmod u=rwx,g=rx,o= 文件`。

下面的权限计算器可以随时验算，底部的“算一算”能帮你练熟。

<iframe class="sim-frame" src="../../sims/perm-calc/main.html" height="720" loading="lazy" title="权限计算器"></iframe>

动画：权限计算器。点格子看字母和数字同时变化，也可以直接输入数字或字母；“算一算”随机出换算题。
{ .sim-caption }

### 5.5.3 `chown` 和 `chgrp`：改属主和属组 { #553 }

`chown`（change owner）修改文件的属主，也可以同时改属组；`chgrp` 只改属组。改属主只有 root 能做，所以要 `sudo`：

```text
xiaoxu@xinghuo:~/ch04$ touch own.txt
xiaoxu@xinghuo:~/ch04$ sudo chown xiaoli own.txt
xiaoxu@xinghuo:~/ch04$ sudo chgrp ai-team own.txt
xiaoxu@xinghuo:~/ch04$ ls -l own.txt
-rw-rw-r-- 1 xiaoli ai-team 0 Nov  1 13:23 own.txt
```

| 写法 | 作用 |
|---|---|
| `chown 用户 文件` | 改属主 |
| `chown 用户:组 文件` | 同时改属主和属组 |
| `chown :组 文件` 或 `chgrp 组 文件` | 只改属组 |
| `chown -R 用户:组 目录` | 递归修改目录及其内容 |

## 5.6 sudo：临时借用管理员权限 { #56 }

### 5.6.1 sudo 是怎样工作的 { #561 }

`sudo 命令` 以 root 的身份运行这一条命令，运行完就回到普通身份。它要求输入的是**你自己的密码**，而不是 root 的密码——管理员不必把 root 密码告诉任何人。输入一次后，15 分钟内再用 sudo 不用重复输入。

谁能用 sudo，写在 `/etc/sudoers` 文件里。Ubuntu 的默认配置中最关键的一行是：

```text
%sudo	ALL=(ALL:ALL) ALL
```

意思是：`sudo` 组（`%` 表示组）的成员，在所有主机上（`ALL`），可以以任何用户和组的身份（`(ALL:ALL)`），运行任何命令（`ALL`）。所以**让一个人能用 sudo，只要把他加进 sudo 组**：`sudo usermod -aG sudo 用户名`（重新登录后生效）。openEuler 和其他 Red Hat 系发行版里，这个组叫 `wheel`。

不在 sudoers 里的用户用 sudo，会被拒绝，而且这次尝试会被记录到日志里：

```text
xiaoli@xinghuo:~$ sudo ls /root
[sudo] password for xiaoli:
xiaoli is not in the sudoers file.
```

`sudo -l` 可以查看自己能用 sudo 做什么：

```text
xiaoxu@xinghuo:~$ sudo -l
（前面几行是默认设置，省略）
User xiaoxu may run the following commands on xinghuo:
    (ALL : ALL) ALL
```

### 5.6.2 sudo 的好习惯 { #562 }

- **只在需要时用**。`ls`、`cat` 自己的文件不需要 sudo；用 sudo 创建的文件属于 root，以后你自己反而改不了。
- **不要用 `sudo su` 长时间待在 root 身份里**。偶尔需要连续做很多管理操作，用完立刻 `exit`。
- **修改 sudoers 必须用 `sudo visudo`**，它会在保存前检查语法。直接用 vim 改错一个字符，所有人都可能用不了 sudo。更好的做法是不动 `/etc/sudoers`，在 `/etc/sudoers.d/` 下新建一个小文件：`sudo visudo -f /etc/sudoers.d/ai-team`。

!!! danger "小心：sudoers 写错会把自己锁在门外"
    `/etc/sudoers` 语法错误时，sudo 会拒绝工作，提示 `sudo: parse error in /etc/sudoers`。如果系统里没有其他管理员手段，只能进入恢复模式修复（WSL 用户可以在 PowerShell 里用 `wsl -u root` 进入）。所以永远用 `visudo`，不要直接编辑。

!!! warning "考点"
    `sudo` 用的是当前用户自己的密码；Ubuntu 中 sudo 组、openEuler 中 wheel 组的成员可以使用 sudo；修改 sudoers 要用 `visudo`。`su - 用户` 要输入目标用户的密码，`su` 不带用户名表示切换到 root。

## 5.7 默认权限与特殊权限 { #57 }

### 5.7.1 umask：新文件的默认权限 { #571 }

新建的文件和目录，权限是怎么来的？答案是 [**umask**](../../appendix/glossary.md#g-umask "权限掩码，从默认最大权限中去掉的位，决定新建文件和目录的默认权限"){ .term }（权限掩码）：系统先从“最大权限”出发（文件 666，目录 777，新文件默认不给 x），再**去掉** umask 中的那些位。

```text
xiaoxu@xinghuo:~$ umask
0002
xiaoxu@xinghuo:~$ touch /tmp/u.txt; mkdir /tmp/u.d
xiaoxu@xinghuo:~$ ls -ld /tmp/u.txt /tmp/u.d
drwxrwxr-x 2 xiaoxu xiaoxu 4096 Nov  1 13:22 /tmp/u.d
-rw-rw-r-- 1 xiaoxu xiaoxu    0 Nov  1 13:22 /tmp/u.txt
```

Ubuntu 普通用户的 umask 是 `0002`（最前面的 0 先不管），即去掉其他人的 w：文件 666 → 664，目录 777 → 775。root 和很多服务器的 umask 是 `0022`，得到的是 644 和 755。`umask 077` 可以把当前终端设置成“新文件只有自己能访问”（文件 600、目录 700）。

### 5.7.2 SUID、SGID 和粘滞位 { #572 }

除了 rwx，还有三个[**特殊权限**](../../appendix/glossary.md#g-特殊权限 "SUID、SGID 和粘滞位三种附加权限，分别用数字 4、2、1 表示"){ .term }，在 `ls -l` 中占用 x 的位置显示（了解即可）：

| 名称 | 数字 | 显示 | 作用 | 典型例子 |
|---|---|---|---|---|
| SUID | 4 | 属主的 x 位变成 `s` | 任何人运行这个程序时，都临时拥有**属主**的权限 | `/usr/bin/passwd` |
| SGID | 2 | 属组的 x 位变成 `s` | 用在目录上：在里面新建的文件自动属于**目录的属组** | 小组共享目录 |
| 粘滞位 | 1 | 其他人的 x 位变成 `t` | 用在目录上：大家都能在里面建文件，但**只能删除自己的文件** | `/tmp` |

```text
xiaoxu@xinghuo:~$ ls -l /usr/bin/passwd
-rwsr-xr-x 1 root root 64152 May 30  2024 /usr/bin/passwd
xiaoxu@xinghuo:~$ ls -ld /tmp
drwxrwxrwt 1 root root 4096 Nov  1 13:19 /tmp
```

`passwd` 有 SUID：普通用户改密码要写 `/etc/shadow`，自己没有这个权限，但运行 `passwd` 时临时拥有了 root 的权限。`/tmp` 是 `1777`：人人能写，但小周在 `/tmp` 建的文件，小李删不掉：

```text
xiaoli@xinghuo:~$ rm /tmp/zhou.txt
rm: cannot remove '/tmp/zhou.txt': Operation not permitted
```

特殊权限的数字写在三位数的前面：`chmod 2775 目录` 设置 SGID，`chmod 1777 目录` 设置粘滞位；字母法是 `chmod g+s 目录`、`chmod +t 目录`。实验 5-2 的共享目录就会用到 SGID。

## 5.8 安全习惯 { #58 }

- **不要 `chmod 777`**。遇到 `Permission denied`，先弄清是谁、要做什么、缺哪一项权限，只加需要的那一项。777 等于把家门钥匙挂在门口，任何能登录服务器的人（包括被黑掉的网站程序）都能改你的文件。
- **最小权限**：给组员需要的权限就够了。代码目录 750（组员能看不能改）或 700，数据目录用组共享，私钥 600。
- **口令要求**：至少 8 位，包含大小写字母、数字和符号；不同系统不用同一个密码；初始密码用 `chage -d 0` 强制首次登录修改。
- **及时清理账号**：组员离开就 `sudo usermod -L` 锁定或 `sudo userdel -r` 删除。
- **服务器优先用 SSH 密钥登录**，并禁止 root 远程登录（第 9 章）。

!!! note "openEuler 怎么做"
    openEuler 上用户管理命令相同，区别有三点：管理员组是 `wheel` 而不是 `sudo`；`useradd` 默认就建家目录、使用 bash，普通用户 UID 同样从 1000 开始；openEuler 默认的口令复杂度检查比 Ubuntu 更严格（要求包含多种字符），设置简单密码时会提示 `BAD PASSWORD`。

!!! cert "证书考点 · HCIA-openEuler · 用户和权限管理"
    用户和组的配置文件、`useradd`/`usermod`/`userdel`/`groupadd`/`passwd`、`su` 与 `sudo`、rwx 权限及数字表示、`chmod`/`chown`、umask、SUID/SGID/粘滞位，属于“用户和权限管理”部分。详见[证书考点对照](../../certificate.md)。

## 5.9 本章常见问题对照 { #59 }

| 现象 | 原因 | 解决 |
|---|---|---|
| `Permission denied` | 当前身份对应的那一组缺少需要的权限 | `ls -l` 看权限和属主属组，`id` 看自己的身份，对照 5.4.3 节判断；只补需要的权限 |
| `./deploy.sh: Permission denied` | 脚本没有 x 权限 | `chmod u+x deploy.sh`，或用 `bash deploy.sh` 运行 |
| `xxx is not in the sudoers file.` | 用户不在 sudo 组 | 由管理员 `sudo usermod -aG sudo xxx`，对方重新登录 |
| 加了组还是没权限 | 组成员关系在登录时读取，当前终端还是旧身份 | 退出重新登录，用 `id` 确认 |
| 新用户登录后没有家目录、没有 Tab 补全 | `useradd` 没加 `-m`、`-s /bin/bash` | `sudo mkhomedir_helper 用户`，`sudo usermod -s /bin/bash 用户` |
| `useradd: user 'xiaoli' already exists` | 用户已存在 | 换个名字，或用 `usermod` 修改 |
| `chmod: changing permissions of 'x': Operation not permitted` | 不是文件属主 | 用 `sudo`，或请属主修改 |
| 用 sudo 建的文件自己改不了 | 文件属于 root | `sudo chown 自己:自己 文件`；以后不需要时别用 sudo |
| 能看到目录里的文件名，但打不开文件 | 目录有 r 没有 x | 给目录加 x |
| 自己的文件却删不掉 | 删除看的是所在目录的 w 权限（或目录有粘滞位） | 检查目录权限 |

## 5.10 AI 与 Linux：多人共用一台 GPU 服务器 { #510 }

AI 团队常常几个人共用一台昂贵的 GPU 服务器。用好本章的知识，可以让大家互不干扰：

- **一人一个账号**，不共用 root。每个人的代码、虚拟环境放在自己的家目录里，出了问题能查到是谁做的（第 7 章的日志会记录用户名）。
- **数据集只放一份**：放在 `/data/datasets` 之类的共享目录，属组为团队组、权限 2775，所有人都能读，不用每人复制一份几十 GB 的数据。
- **模型权重只读共享**：下载好的大模型放在共享目录，权限 2755 或 755，防止有人误删。
- **用组区分角色**：标注人员只需要数据目录，算法人员需要数据和模型目录，用不同的组授权。
- **谨慎给 sudo**：装驱动、装系统软件才需要 sudo；Python 包装在各自的虚拟环境里（第 6 章），不需要 sudo。

第 8 章还会学习用 `nvidia-smi` 查看 GPU 被哪个用户的哪个程序占用。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 5-1 | ★ 必做 | 20 分钟 | 给组员开账号：建组、建用户、设初始密码并强制修改 |
    | 实验 5-2 | ★ 必做 | 25 分钟 | 共享目录与权限：组内共享数据、个人代码私有，切换用户验证 |
    | 实验 5-3 | ☆ 选做 | 20 分钟 | 权限故障排查：4 个 Permission denied 现场 |

    本章实验会创建用户和修改系统目录，请在自己的 WSL、虚拟机或云服务器上做。运行结果是编者在 Ubuntu 24.04 上实际运行得到的，UID、GID 和时间以你的电脑为准。

### 实验 5-1 ★ 给组员开账号 { #5-1 }

**实验目的**

1. 会用 `groupadd`、`useradd`、`passwd`、`chage` 创建组和用户；
2. 能读懂 `/etc/passwd`、`/etc/group` 中新增的行；
3. 会用 `su -` 切换用户，体验首次登录强制改密码。

**实验环境**：Ubuntu 24.04，当前用户能使用 sudo。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：

1. **建组和用户。**

    ```bash
    sudo groupadd ai-team
    sudo useradd -m -s /bin/bash -G ai-team xiaoli
    sudo useradd -m -s /bin/bash -G ai-team xiaozhou
    sudo useradd -m -s /bin/bash -G ai-team xiaochen
    ```

2. **检查。** 运行 `tail -3 /etc/passwd`、`grep ai-team /etc/group`、`id xiaoli`、`ls -l /home`，结果应与 5.2、5.3 节的输出类似。
3. **设置初始密码并强制首次修改。** 以 xiaoli 为例（另外两人照做）：

    ```bash
    sudo passwd xiaoli
    sudo chage -d 0 xiaoli
    sudo chage -l xiaoli
    ```

4. **体验首次登录。** 运行 `su - xiaoli`，输入初始密码，按提示先输入一次当前密码，再输入两次新密码。成功后运行 `whoami`、`pwd`、`id`，然后 `exit`。

第二档 · 改一改：

1. 把自己也加入 `ai-team` 组（**注意 `-aG`**），用 `id` 查看；关掉终端重新打开后，再用不带参数的 `id` 查看，比较两次的差别。
2. 再建一个临时用户 `test01`，然后用 `sudo userdel -r test01` 删除，确认 `/home/test01` 也没了。
3. 以 xiaoli 身份运行 `sudo ls /root`，记下报错。

第三档 · 挑战（选做）：用 `sudo usermod -c "小李 数据标注" xiaoli` 写入说明，再看 `/etc/passwd` 里那一行有什么变化；用 `sudo usermod -L xiaoli` 锁定账号，看看 `sudo grep xiaoli /etc/shadow` 的密码字段前面多了什么，然后再用 `-U` 解锁。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| `/etc/passwd` 中 xiaoli 的一行 | |
| `/etc/group` 中 ai-team 的一行 | |
| `id xiaoli` 的结果，指出主组和附加组 | |
| 首次登录时的提示 | |
| 加入 ai-team 后，重新登录前后 `id` 的区别 | |
| xiaoli 使用 sudo 的报错 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `groupadd: group 'ai-team' already exists` | 组已经建过 | 跳过这一步 |
| `su: Authentication failure` | 密码输错 | 重新输入；忘了就用 `sudo passwd xiaoli` 重设 |
| 改新密码时提示 `You must choose a longer password.` | 新密码太短，Ubuntu 默认要求至少 8 位 | 用 8 位以上、含大小写字母和数字的密码 |
| `su - xiaoli` 后提示符是 `$ ` 而不是 `xiaoli@xinghuo:~$` | 建用户时没加 `-s /bin/bash` | `sudo usermod -s /bin/bash xiaoli` |

**思考与练习**

1. 为什么管理员给用户设置初始密码后，要强制用户第一次登录时修改？
2. `su - xiaoli` 和 `sudo su - xiaoli` 分别要输入谁的密码？为什么？

**实验报告要求**：提交记录表，附首次登录改密码过程的截图。

### 实验 5-2 ★ 共享目录与权限 { #5-2 }

**实验目的**

1. 会用 `chown`、`chmod` 设置目录的属组和权限，理解 SGID 的作用；
2. 能为“组内共享”和“个人私有”两种需求设计权限；
3. 会切换用户验证权限设置是否正确。

**实验环境**：Ubuntu 24.04，已完成实验 5-1。

**实验数据**：无。

**实验步骤**

第一档 · 跑通：

1. **建共享数据目录。** 属组设为 `ai-team`，权限 2775（SGID + 组可读写）：

    ```text
    xiaoxu@xinghuo:~$ sudo mkdir -p /srv/ai-team/data
    xiaoxu@xinghuo:~$ sudo chown root:ai-team /srv/ai-team/data
    xiaoxu@xinghuo:~$ sudo chmod 2775 /srv/ai-team/data
    xiaoxu@xinghuo:~$ ls -ld /srv/ai-team/data
    drwxrwsr-x 2 root ai-team 4096 Nov  1 13:22 /srv/ai-team/data
    ```

    属组的 x 位显示为 `s`，说明 SGID 已设置。

2. **两位组员各写一个文件。** 分别 `su - xiaoli`、`su - xiaozhou`，在共享目录里建文件后 `exit`：

    ```bash
    echo "xiaoli 的数据" > /srv/ai-team/data/xiaoli.csv
    ```

    回到小许，查看：

    ```text
    xiaoxu@xinghuo:~$ ls -l /srv/ai-team/data
    total 8
    -rw-rw-r-- 1 xiaoli   ai-team 17 Nov  1 13:22 xiaoli.csv
    -rw-rw-r-- 1 xiaozhou ai-team 19 Nov  1 13:22 xiaozhou.csv
    ```

    两个文件的属组都**自动**是 `ai-team`（SGID 的作用），而不是各人的主组；权限 `rw-rw-r--` 来自 umask 0002，组员可以互相修改。

3. **个人代码目录私有。** 以小周的身份建代码目录，让组员只能看、不能改，外人看不到：

    ```bash
    su - xiaozhou
    mkdir ~/code
    echo "print(1)" > ~/code/train.py
    chmod 750 ~        # 家目录：组员能进，外人不能
    chmod 755 ~/code   # 代码目录：能进来的人都能看
    chmod 644 ~/code/train.py
    exit
    ```

4. **验证。** 用 `su - xiaoli` 切换成小李，依次尝试：

    ```text
    xiaoli@xinghuo:~$ ls /home/xiaozhou/code
    ls: cannot access '/home/xiaozhou/code': Permission denied
    xiaoli@xinghuo:~$ echo x >> /home/xiaozhou/code/train.py
    -bash: /home/xiaozhou/code/train.py: Permission denied
    ```

    小李连目录都进不去！想一想为什么（提示：小周家目录的属组是 `xiaozhou` 而不是 `ai-team`，小李对它来说是“其他人”）。

第二档 · 改一改：

1. 让 ai-team 的组员能**查看**小周的代码但不能修改：`sudo chgrp ai-team /home/xiaozhou`，再以小李身份验证 `cat` 能成功、`echo x >>` 仍然失败。写下你的推理过程。
2. 以小周身份删除共享目录里小李的文件 `xiaoli.csv`，能删掉吗？为什么？（提示：删除看目录的 w 权限。做完后让小李重新建一个。）
3. 以 `laoma` 这样不在组里的身份（可以新建一个用户）尝试在共享目录里建文件，记下报错。

第三档 · 挑战（选做）：给共享目录加上粘滞位 `sudo chmod +t /srv/ai-team/data`（数字是 3775），再重复第二档第 2 题，结果有什么不同？这样设置有什么好处和坏处？

**实验记录表**

| 项目 | 你的命令 | 结果 |
|---|---|---|
| 共享目录的 `ls -ld` | | |
| 组员新建文件的属组 | — | |
| 小李访问小周代码（改属组前） | | |
| 小李访问小周代码（改属组后） | | |
| 小周能否删除小李的文件 | | |
| 不在组里的用户在共享目录建文件 | | |
| 加粘滞位后的变化 | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| 组员在共享目录里建文件 `Permission denied` | 加入组之前就登录了，身份没更新；或目录权限不是 775 | 重新 `su -` 登录；`ls -ld` 检查 |
| 新文件的属组还是个人组 | 没有设置 SGID | `sudo chmod g+s /srv/ai-team/data`，SGID 只影响之后新建的文件 |
| 组员能看不能改彼此的文件 | 文件权限是 644（umask 是 0022） | `chmod g+w 文件`，或在 `~/.bashrc` 里设置 `umask 002` |

**思考与练习**

1. 画一张表，列出小许、小李、老马（不在组里）对 `/srv/ai-team/data` 和 `/home/xiaozhou/code/train.py` 分别有哪些权限。
2. 如果直接 `chmod -R 777 /srv/ai-team`，表面上“大家都能用了”，会带来哪些风险？

**实验报告要求**：提交记录表和第 1 题的权限表，附验证过程截图。

### 实验 5-3 ☆ 权限故障排查 { #5-3 }

**实验目的**

1. 能根据 `Permission denied` 报错、`ls -l` 和 `id` 的结果找出原因；
2. 用最小的修改解决问题，不使用 `chmod 777`。

**实验环境**：Ubuntu 24.04，已完成实验 5-1、5-2；也可以先用[谁能打开这个文件](../../sims/who-can/index.md)动画推理。

**实验数据**：下面的 4 个“现场”，按说明自己布置。

**实验步骤**

第一档 · 跑通：先布置现场，再以指定身份复现报错，写出原因和修复命令。

| 现场 | 布置（以小许身份运行） | 复现（以指定身份） |
|---|---|---|
| ① 脚本跑不起来 | `printf 'echo 部署完成\n' > ~/deploy.sh` | 小许：`./deploy.sh` |
| ② 看不了组里的报告 | `sudo install -d -m 700 -o xiaoli -g ai-team /srv/ai-team/report && sudo touch /srv/ai-team/report/周报.md` | 小周：`ls /srv/ai-team/report` |
| ③ 改不了配置文件 | `sudo cp ~/ch04/app.conf /opt/app.conf` | 小许：`echo "debug = true" >> /opt/app.conf` |
| ④ 自己的文件却打不开 | `echo 秘密 > ~/a.txt && chmod 077 ~/a.txt` | 小许：`cat ~/a.txt` |

参考：现场 ① 的报错是 `bash: ./deploy.sh: Permission denied`，原因是[文件权限](../../appendix/glossary.md#g-文件权限 "规定属主、属组、其他人对文件或目录能否读（r）、写（w）、执行（x）的设置"){ .term } `-rw-rw-r--` 中属主没有 x，修复命令 `chmod u+x ~/deploy.sh`。

第二档 · 改一改：对每个现场写出**最小的**修复命令并验证。现场 ③ 要求给出两种办法：用 `sudo` 修改一次，或者把文件的属主改成小许（`sudo chown`）以后自己维护；说说各适合什么情况。

第三档 · 挑战（选做）：现场 ④ 中，属组和其他人都有 rwx，为什么属主自己反而打不开？用 5.4.3 节的判断顺序解释。如果这时以小李（在 xiaoxu 组吗？）的身份访问 `~/a.txt`，能打开吗？（提示：别忘了小许家目录本身的权限 `drwxr-x---`。）

**实验记录表**

| 现场 | 报错 | 原因（哪个身份、哪一组、缺什么） | 修复命令 |
|---|---|---|---|
| ① | | | |
| ② | | | |
| ③ | | | |
| ④ | | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `install: invalid user 'xiaoli'` | 没完成实验 5-1 | 先建好用户 |
| 修好后仍然报错 | 改错了文件，或身份不对 | 用 `ls -l` 和 `id` 重新核对 |

**思考与练习**

1. 总结排查 `Permission denied` 的步骤：先看什么，再看什么？
2. 为什么说 `chmod 777` 是“懒惰的修复”？

**实验报告要求**：提交记录表。

## 本章小结

- Linux 是多用户系统。**root**（UID 0）权限最高，系统用户 UID 1～999，普通用户从 1000 开始。平时用普通用户，需要时用 **sudo**。
- **/etc/passwd** 7 个字段（用户名:x:UID:GID:说明:家目录:Shell），**/etc/shadow** 保存加密的密码（普通用户不能读），**/etc/group** 4 个字段（组名:x:GID:成员）。每个用户有一个**主组**，可以有多个**附加组**。
- 管理：`groupadd`；`useradd -m -s /bin/bash -G 组 用户`；`passwd` 设置密码，`chage -d 0` 强制首次修改；`usermod -aG`（一定带 `-a`）；`userdel -r`；`su - 用户` 切换；`id`、`groups` 查看。
- **权限**分属主、属组、其他人三组，每组 r、w、x。对目录：r 列出、w 增删文件、x 进入。判断顺序：root → 属主 → 属组 → 其他人，只看第一个对上的那组。删除文件看所在目录的 w。
- `chmod` 字母法（`u+x`、`g-w`、`o=r`、`a=r`）和数字法（r=4、w=2、x=1；755、644、600、750）；`chown 用户:组`、`chgrp`、`-R` 递归。
- `sudo` 用自己的密码，sudo 组（openEuler 为 wheel 组）可用；改 sudoers 用 `visudo`。
- **umask** 决定新文件的默认权限（Ubuntu 普通用户 0002 → 文件 664、目录 775）。特殊权限：**SUID**（`passwd`）、**SGID**（共享目录新文件继承属组）、**粘滞位**（`/tmp` 只能删自己的文件）。
- 安全习惯：不 `chmod 777`，最小权限，强口令，及时清理账号。

```mermaid
mindmap
  root((第 5 章<br/>用户 组 权限))
    多用户
      root UID 0
      系统用户 1-999
      普通用户 1000+
    配置文件
      passwd 7 字段
      shadow 加密密码
      group 4 字段
      主组 附加组
    管理命令
      useradd -m -s -G
      passwd chage
      usermod -aG
      userdel -r
      su -
    文件权限
      属主 属组 其他人
      rwx 文件和目录
      判断顺序
    修改权限
      chmod 字母法
      chmod 数字法 755 644
      chown chgrp
    sudo
      自己的密码
      sudo 组 wheel 组
      visudo
    默认与特殊
      umask
      SUID SGID 粘滞位
```

**下一章预告**

账号和权限准备好了，接下来要给情感分析应用准备运行环境：Python 3.12、几个第三方库和 Nginx 网页服务器。下一章学习**软件安装与包管理**：什么是软件源、怎样换成国内镜像、用 `apt` 安装和卸载软件、用 `venv` 给项目建独立的 Python 环境。你会发现，sudo 在这一章用得最多。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref5-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref5-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第 9 章“权限”讲 id、chmod、umask、su、sudo、chown，与本章对应。</span>
- <span id="ref5-2"></span>[2] 鸟哥. 鸟哥的 Linux 私房菜：基础学习篇[M]. 4 版. 北京: 人民邮电出版社, 2018.
    <span class="ref-note">第 5 章讲文件权限与目录配置，第 13 章讲账号管理与权限设置，内容更深入。</span>

**官方文档**

- <span id="ref5-3"></span>[3] KERRISK M. passwd(5) — Linux manual page[EB/OL]. [2026-11-01]. <https://man7.org/linux/man-pages/man5/passwd.5.html>.
    <span class="ref-note">`/etc/passwd` 文件格式的权威说明，对应 5.2.1 节；`shadow(5)`、`group(5)` 在同一网站可以查到。</span>
- <span id="ref5-4"></span>[4] Ubuntu. Security - Users[EB/OL]. [2026-11-01]. <https://documentation.ubuntu.com/server/how-to/security/user-management/>.
    <span class="ref-note">Ubuntu Server 官方文档的用户管理部分，包括 root 账号默认锁定、sudo 组、adduser 和口令策略，对应 5.1 节和 5.6 节。</span>
- <span id="ref5-5"></span>[5] Todd C. Miller. Sudoers Manual[EB/OL]. [2026-11-01]. <https://www.sudo.ws/docs/man/sudoers.man/>.
    <span class="ref-note">sudo 官方手册中 sudoers 文件的语法说明，`%sudo ALL=(ALL:ALL) ALL` 的含义见“User specification”一节，对应 5.6.1 节。</span>
- <span id="ref5-6"></span>[6] KERRISK M. chmod(2) — Linux manual page[EB/OL]. [2026-11-01]. <https://man7.org/linux/man-pages/man2/chmod.2.html>.
    <span class="ref-note">权限位（包括 S_ISUID、S_ISGID、S_ISVTX 特殊位）的八进制取值，对应 5.5 节和 5.7.2 节。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="A" markdown>

**1.** Linux 中 root 用户的 UID 是（　　）。

- A. 0
- B. 1
- C. 1000
- D. 65535

</div>

??? tip "答案与解析"
    **答案：A**

    root 的 UID 是 0；系统用户一般是 1～999，普通用户从 1000 开始。

    考查：UID · 认知层次：记忆 · [回看 5.1](#51)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**2.** 保存用户加密后密码的文件是（　　）。

- A. `/etc/passwd`
- B. `/etc/group`
- C. `/etc/shadow`
- D. `/etc/sudoers`

</div>

??? tip "答案与解析"
    **答案：C**

    `/etc/passwd` 的密码字段只是一个 `x` 占位，加密的密码在只有 root 能读的 `/etc/shadow` 中。

    考查：用户配置文件 · 认知层次：记忆 · [回看 5.2.2](#522)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**3.** `/etc/passwd` 中一行为 `xiaoli:x:1001:1002::/home/xiaoli:/bin/bash`，其中 `1002` 表示（　　）。

- A. 用户的 UID
- B. 用户的家目录编号
- C. 附加组的 GID
- D. 用户主组的 GID

</div>

??? tip "答案与解析"
    **答案：D**

    第 3 个字段是 UID（1001），第 4 个字段是主组的 GID（1002）。附加组记录在 `/etc/group` 中。

    考查：/etc/passwd 字段 · 认知层次：理解 · [回看 5.2.1](#521)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**4.** 要把已有用户 xiaoxu 追加到 ai-team 组，同时保留他原来的附加组，正确的命令是（　　）。

- A. `sudo usermod -G ai-team xiaoxu`
- B. `sudo usermod -aG ai-team xiaoxu`
- C. `sudo useradd -G ai-team xiaoxu`
- D. `sudo groupadd ai-team xiaoxu`

</div>

??? tip "答案与解析"
    **答案：B**

    `-a` 表示追加。A 会用 ai-team 替换原有的全部附加组，可能让他失去 sudo 权限；C 是新建用户；D 是新建组。

    考查：usermod -aG · 认知层次：应用 · [回看 5.3.4](#534)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**5.** 文件权限 `rwxr-x---` 用数字表示是（　　）。

- A. 755
- B. 740
- C. 750
- D. 650

</div>

??? tip "答案与解析"
    **答案：C**

    rwx = 4+2+1 = 7，r-x = 4+0+1 = 5，--- = 0，合起来是 750。

    考查：权限数字换算 · 认知层次：应用 · [回看 5.5.2](#552)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**6.** 执行 `chmod 644 a.txt` 后，`ls -l` 显示的权限是（　　）。

- A. `-rw-r--r--`
- B. `-rwxr--r--`
- C. `-rw-rw-r--`
- D. `-r--r--r--`

</div>

??? tip "答案与解析"
    **答案：A**

    6 = rw-，4 = r--，4 = r--。

    考查：权限数字换算 · 认知层次：应用 · [回看 5.5.2](#552)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**7.** 对于目录来说，x 权限表示（　　）。

- A. 可以执行目录中的程序
- B. 可以进入该目录（cd）并访问其中的文件
- C. 可以列出目录中的文件名
- D. 可以删除该目录

</div>

??? tip "答案与解析"
    **答案：B**

    目录的 r 是列出内容，w 是增删文件，x 是进入和访问其中的文件。

    考查：目录权限 · 认知层次：理解 · [回看 5.4.2](#542)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**8.** 普通用户 xiaoxu 运行 `sudo apt update` 时，提示 `[sudo] password for xiaoxu:`，应输入（　　）。

- A. root 的密码
- B. 管理员老马的密码
- C. 任意密码都可以
- D. xiaoxu 自己的密码

</div>

??? tip "答案与解析"
    **答案：D**

    sudo 验证的是当前用户自己的密码，确认“是你本人在操作”，再根据 sudoers 判断你是否有权以 root 身份执行。

    考查：sudo · 认知层次：理解 · [回看 5.6.1](#561)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**9.** 用户的 umask 为 `0022` 时，新建的普通文件默认权限是（　　）。

- A. 755
- B. 664
- C. 644
- D. 600

</div>

??? tip "答案与解析"
    **答案：C**

    文件的最大默认权限是 666，去掉 022 后为 644；目录则是 777 去掉 022 得 755。

    考查：umask · 认知层次：应用 · [回看 5.7.1](#571)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** 关于 `sudo useradd -m -s /bin/bash -G ai-team xiaoli`，下列说法正确的有（　　）。

- A. 会创建家目录 `/home/xiaoli`
- B. 登录 Shell 是 bash
- C. 主组是 ai-team
- D. ai-team 是 xiaoli 的附加组

</div>

??? tip "答案与解析"
    **答案：ABD**

    `-G` 指定附加组；主组由 `-g` 指定，不写时 Ubuntu 自动创建同名组 xiaoli 作为主组。

    考查：useradd 选项 · 认知层次：理解 · [回看 5.3.1](#531)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="AC" markdown>

**11.** 能让 `deploy.sh` 的属主获得执行权限的命令有（　　）。

- A. `chmod u+x deploy.sh`
- B. `chmod o+x deploy.sh`
- C. `chmod 744 deploy.sh`
- D. `chmod 644 deploy.sh`

</div>

??? tip "答案与解析"
    **答案：AC**

    `u+x` 给属主加执行权限；744 的第一位 7 = rwx。`o+x` 只给其他人；644 的第一位 6 = rw-，没有 x。

    考查：chmod · 认知层次：应用 · [回看 5.5](#55)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BCD" markdown>

**12.** 关于特殊权限，下列说法正确的有（　　）。

- A. 粘滞位用在普通文件上，使文件不能被修改
- B. `/usr/bin/passwd` 设置了 SUID，普通用户运行时临时拥有 root 的权限
- C. 目录设置 SGID 后，在其中新建的文件自动属于目录的属组
- D. `/tmp` 设置了粘滞位，用户只能删除自己的文件

</div>

??? tip "答案与解析"
    **答案：BCD**

    粘滞位用在目录上，作用是“只能删除自己的文件”，不是禁止修改文件。

    考查：特殊权限 · 认知层次：理解 · [回看 5.7.2](#572)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="AD" markdown>

**13.** 下列做法中，符合安全习惯的有（　　）。

- A. 平时使用普通用户，需要管理员权限时使用 sudo
- B. 遇到 Permission denied 就把目录改成 777
- C. 为方便管理，所有组员共用一个账号
- D. 修改 sudoers 时使用 `visudo`

</div>

??? tip "答案与解析"
    **答案：AD**

    777 让任何人都能改文件，风险极大；共用账号无法区分是谁做的操作，也无法单独收回权限。

    考查：安全习惯 · 认知层次：评价 · [回看 5.8](#58)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** 能否删除一个文件，取决于这个文件本身有没有 w 权限。

</div>

??? tip "答案与解析"
    **答案：×**

    删除文件是修改目录的内容，看的是文件所在**目录**的 w（和 x）权限；目录设置了粘滞位时，还要求是文件的属主。

    考查：目录的 w 权限 · 认知层次：理解 · [回看 5.4.2](#542)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** 文件权限为 `----rwxrwx` 时，文件的属主本人不能读取这个文件（不考虑 root）。

</div>

??? tip "答案与解析"
    **答案：√**

    系统按属主、属组、其他人的顺序找到第一个符合的身份，只看那一组权限。属主对应第一组 `---`，所以被拒绝。

    考查：权限判断顺序 · 认知层次：分析 · [回看 5.4.3](#543)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** 用 `usermod -aG` 把用户加入新组后，该用户已经打开的终端立即获得新组的权限。

</div>

??? tip "答案与解析"
    **答案：×**

    组成员关系在登录时读取，需要退出重新登录（或重新 `su -`）才生效。

    考查：组成员生效 · 认知层次：理解 · [回看 5.3.4](#534)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** `/etc/passwd` 文件所有用户都可以读取。

</div>

??? tip "答案与解析"
    **答案：√**

    它的权限是 `-rw-r--r--`，很多程序需要查用户名和 UID，所以人人可读；正因如此，密码被移到了 `/etc/shadow`。

    考查：/etc/passwd · 认知层次：记忆 · [回看 5.2.1](#521)
    { .quiz-meta }

**四、简答题**

**18.** 文件 `report.md` 的 `ls -l` 显示为 `-rw-r----- 1 xiaoli ai-team 120 Nov 1 13:22 report.md`。请分别说明 xiaoli、ai-team 组的成员 xiaozhou、不在该组的 laoma 对这个文件能做什么（假设他们都能进入文件所在的目录）。

??? tip "答案与解析"
    **参考答案：** 权限为 640。xiaoli 是属主，对应 `rw-`，能读能改，不能执行；xiaozhou 不是属主但在 ai-team 组，对应 `r--`，只能读；laoma 既不是属主也不在组内，算其他人，对应 `---`，什么都不能做，`cat` 时报 `Permission denied`。

    考查：读懂权限 · 认知层次：分析 · [回看 5.4](#54)
    { .quiz-meta }

**19.** 写出完成下列任务的命令：建一个 `/srv/proj` 目录，属组为 `ai-team`，组内成员都能在里面新建和修改文件，新文件自动属于 `ai-team`，其他人只能查看。

??? tip "答案与解析"
    **参考答案：** `sudo mkdir -p /srv/proj`；`sudo chown root:ai-team /srv/proj`（或 `sudo chgrp ai-team /srv/proj`）；`sudo chmod 2775 /srv/proj`。2 是 SGID，使新文件继承属组；775 让属主和属组可读写进入，其他人只能读和进入。用 `ls -ld /srv/proj` 检查，应显示 `drwxrwsr-x`。

    考查：共享目录 · 认知层次：应用 · [回看实验 5-2](#5-2)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成并写出命令：① 新建用户 `stu01`，要有家目录、使用 bash；② 设置密码并要求首次登录修改；③ 在 `stu01` 的家目录里建 `notes.txt`，属主改为 `stu01`，权限设为只有属主能读写；④ 用 `ls -l` 验证；⑤ 删除用户 `stu01` 及其家目录。

??? tip "答案与解析"
    **参考做法：** ① `sudo useradd -m -s /bin/bash stu01`；② `sudo passwd stu01`，`sudo chage -d 0 stu01`；③ `sudo touch /home/stu01/notes.txt`，`sudo chown stu01:stu01 /home/stu01/notes.txt`，`sudo chmod 600 /home/stu01/notes.txt`；④ `sudo ls -l /home/stu01`，应显示 `-rw------- 1 stu01 stu01 0 … notes.txt`（家目录是 750，普通用户看不到里面，所以要 sudo）；⑤ `sudo userdel -r stu01`。

    考查：用户与权限综合 · 认知层次：应用 · [回看 5.3](#53)
    { .quiz-meta }
