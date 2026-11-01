---
title: 第 8 章 磁盘、文件系统与系统监控
description: 认识硬盘、分区、文件系统和挂载，给服务器加数据盘并设置开机自动挂载，用 LVM 不停机扩容；用 df、du、find 找出谁占了空间；用 top、free、vmstat、iostat 判断系统变慢的原因，学会加 swap 和日志轮转；用 nvidia-smi 看 GPU
---

# 第 8 章 磁盘、文件系统与系统监控

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 本章 3 个实验安排在课后完成（★ 必做 2 个）

## 学习目标

学完本章，你应该能够：

1. **解释**硬盘、分区、文件系统、挂载点之间的关系，**读懂** `lsblk`、`df -h` 的输出（理解）；
2. **会用** `fdisk`、`mkfs.ext4`、`mount` 给服务器加一块数据盘，**会写** `/etc/fstab` 让它开机自动挂载（应用）；
3. **说出** LVM 物理卷、卷组、逻辑卷三层的关系，**会用** `lvextend` 在线扩容（理解、应用）；
4. **会用** `df`、`du`、`find` 找出占空间的目录和文件，并安全地清理（应用）；
5. **会用** `uptime`、`top`、`free`、`vmstat`、`iostat` 判断系统变慢是因为 CPU、内存还是磁盘，**解释** load average 和 available 的含义（分析）；
6. **会**加 swap、配置日志轮转，**读懂** `nvidia-smi` 的输出（应用、了解）。

!!! info "先修要求"
    学完第 3、5、7 章，会用 `ls -l`、`sudo`、`top`、`systemctl`。8.2、8.3 节要给系统“加硬盘”：用虚拟机或云服务器的同学可以真的加一块；用 WSL 的同学按 8.2 节的“文件模拟磁盘”方法练习，效果相同。**分区和格式化会清空数据，只在新加的空盘上操作。**

??? abstract "本章概念清单（8 个，点击查看定义和例子）"
    1. [分区](../../appendix/glossary.md#g-分区)
    2. [文件系统](../../appendix/glossary.md#g-文件系统)
    3. [挂载](../../appendix/glossary.md#g-挂载)
    4. [fstab](../../appendix/glossary.md#g-fstab)
    5. [LVM](../../appendix/glossary.md#g-LVM)
    6. [平均负载](../../appendix/glossary.md#g-平均负载)
    7. [交换空间](../../appendix/glossary.md#g-交换空间)
    8. [日志轮转](../../appendix/glossary.md#g-日志轮转)

## 情景导入

星火小组开始训练自己的模型了。小周每训练一轮就存一个检查点，一个 60 MB；调试时打开的详细日志忘了关，一天写几百 MB。某天中午，情感分析应用突然报错：

```text
OSError: [Errno 28] No space left on device
```

硬盘满了。与此同时，组员抱怨服务器“特别卡”，敲个命令要等好几秒。

老马让小许先别慌：“一个一个来。先看是哪块盘满了、谁占的；再看卡是因为 CPU 忙、内存不够还是硬盘在狂写。顺便，下周学校给我们加一块 10 GB 的数据盘，模型以后放那上面；模型越来越大，最好用 LVM，不够了随时扩。”

这一章，小许要学会管理硬盘：认识分区和挂载，加一块新硬盘，用 LVM 不停机扩容；找出“空间杀手”并清理；最后学会给系统“把脉”，找出变慢的原因。

## 8.1 磁盘、分区与文件系统 { #81 }

### 8.1.1 硬盘在 Linux 里叫什么 { #811 }

第 3 章说过“一切皆文件”，硬盘也是 `/dev` 下的一个文件：

| 设备文件 | 是什么 |
|---|---|
| `/dev/sda`、`/dev/sdb`、`/dev/sdc` | 第 1、2、3 块 SATA/SCSI 硬盘（虚拟机、很多服务器上都是这个名字） |
| `/dev/nvme0n1`、`/dev/nvme1n1` | NVMe 固态硬盘（新笔记本、新服务器常见） |
| `/dev/vda`、`/dev/vdb` | 部分云服务器的虚拟硬盘 |

一块硬盘可以划分成几个独立的区域，叫[**分区**](../../appendix/glossary.md#g-分区 "把一块硬盘划分成的若干独立区域，每个分区可以单独格式化和挂载"){ .term }，就像把一个大仓库隔成几间。分区的名字是在硬盘名后面加编号：`/dev/sdb1` 是 sdb 的第 1 个分区；NVMe 硬盘中间多一个 `p`，如 `/dev/nvme0n1p1`。

`lsblk`（list block devices）把硬盘和分区画成一棵树，是看硬盘最常用的命令。下面是星火服务器（一台云上的 Ubuntu 24.04 虚拟机）刚加上一块 10 GB 数据盘时的样子：

```text
xiaoxu@xinghuo:~$ lsblk
NAME    MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda       8:0    0   20G  0 disk 
├─sda1    8:1    0   19G  0 part /
├─sda14   8:14   0    4M  0 part 
├─sda15   8:15   0  106M  0 part /boot/efi
└─sda16 259:0    0  913M  0 part /boot
sdb       8:16   0   10G  0 disk 
```

| 列 | 含义 |
|---|---|
| `NAME` | 设备名，`├─`、`└─` 表示是上面那块硬盘的分区 |
| `SIZE` | 大小 |
| `TYPE` | `disk` 整块硬盘，`part` 分区，`lvm` 逻辑卷（8.3 节） |
| `MOUNTPOINTS` | 挂载在哪个目录（8.1.3 节） |

系统盘 sda 有 20 GB，分成 4 个区：最大的 sda1 挂在根目录 `/`，sda15、sda16 是开机用的 `/boot/efi` 和 `/boot`，sda14 是给引导程序留的 4 MB 小分区。新加的 sdb 下面什么也没有：还没有分区，也没有挂载，系统还不能用它存文件。

你在自己的虚拟机里看到的会不一样，比如用 VirtualBox 安装的 Ubuntu 一般是 sda1（启动分区）和 sda2（根目录）；WSL 里会看到几个 `sd` 开头的虚拟盘，不用管它们。

### 8.1.2 文件系统：格式化是在做什么 { #812 }

分好的区还不能直接存文件，就像空仓库还没装货架。[**文件系统**](../../appendix/glossary.md#g-文件系统 "在分区上组织和存放文件的方式，格式化就是建立文件系统；Linux 常用 ext4、xfs"){ .term }规定了文件怎样摆放、怎样编号、目录怎样组织；**格式化**就是在分区上建立文件系统，相当于装好货架、贴好编号，同时会清空分区里原有的一切。

| 文件系统 | 常见于 | 说明 |
|---|---|---|
| **ext4** | Ubuntu、Debian 的默认选择 | 成熟稳定，本书使用 |
| **xfs** | openEuler、RHEL 的默认选择 | 适合大文件、大容量 |
| vfat（FAT32） | U 盘、`/boot/efi` 启动分区 | Windows、Linux、手机都能读写 |
| NTFS | Windows 硬盘 | Linux 也能读写（Ubuntu 24.04 内核自带 ntfs3 驱动） |
| tmpfs | `/run`、`/dev/shm` | 放在内存里的临时文件系统，重启就没了 |

`lsblk -f` 可以看每个分区的文件系统类型（FSTYPE）和编号（UUID）：

```text
xiaoxu@xinghuo:~$ lsblk -f /dev/sda
NAME    FSTYPE FSVER LABEL           UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda                                                                                      
├─sda1  ext4   1.0   cloudimg-rootfs 59134bd0-a76f-4ea0-8e4a-770b2e1eafc2   16.7G     9% /
├─sda14                                                                                  
├─sda15 vfat   FAT32 UEFI            0E9D-3FD8                              98.2M     6% /boot/efi
└─sda16 ext4   1.0   BOOT            b4f0deba-ce7d-45dc-9999-0427f2720320  755.4M     7% /boot
```

WSL 的同学可以看看 Windows 的 C 盘：它在 Ubuntu 里出现在 `/mnt/c`，这是 WSL 帮你挂载好的，在 Ubuntu 里也能直接读写 Windows 的文件（但速度比 Ubuntu 自己的目录慢，项目文件建议放在 `~` 下）。

### 8.1.3 挂载：把分区接到目录树上 { #813 }

Windows 给每个分区一个盘符（C:、D:）。Linux 只有一棵目录树，分区要[**挂载**](../../appendix/glossary.md#g-挂载 "把一个分区接到目录树的某个目录（挂载点）上，此后读写该目录就是读写这个分区"){ .term }（mount）到树上的某个目录才能用，这个目录叫**挂载点**。挂载以后，往这个目录里存的东西，实际都存进了那个分区。

`df -h` 列出所有已挂载的文件系统和使用情况（`-h` 表示用 G、M 这样好读的单位）：

```text
xiaoxu@xinghuo:~$ df -h
Filesystem      Size  Used Avail Use% Mounted on
tmpfs           291M 1000K  290M   1% /run
/dev/sda1        19G  1.7G   17G   9% /
tmpfs           1.5G     0  1.5G   0% /dev/shm
tmpfs           5.0M     0  5.0M   0% /run/lock
/dev/sda16      881M   64M  756M   8% /boot
/dev/sda15      105M  6.2M   99M   6% /boot/efi
tmpfs           291M   12K  291M   1% /run/user/1000
```

| 列 | 含义 |
|---|---|
| `Filesystem` | 哪个分区（`tmpfs` 是内存里的临时文件系统） |
| `Size`、`Used`、`Avail` | 总大小、已用、可用 |
| `Use%` | 使用率，**超过 90% 就要警惕** |
| `Mounted on` | 挂载点 |

想知道某个文件或目录在哪个分区上，用 `df -h 路径`，它会找出离这个路径最近的挂载点。比如 `/home/xiaoxu` 下面没有单独挂载的分区，就属于挂在 `/` 上的 sda1。

下面的动画演示了挂载的效果：先格式化新盘的分区，把它挂到 `/data`，再往目录树里写文件，看文件实际存在哪块盘上。

<iframe class="sim-frame" src="../../sims/mount-map/main.html" height="980" loading="lazy" title="分区与挂载"></iframe>

动画：分区与挂载。点分区、点目录，按“挂载”；在下方写入文件，目录树会标出文件存在哪个分区；被新挂载挡住的旧文件显示为删除线。
{ .sim-caption }

!!! warning "考点"
    硬盘设备文件的命名（sda、sdb1、nvme0n1p1）、分区、文件系统（ext4、xfs）、挂载点的概念，`lsblk`、`df -h` 的作用和输出，常考选择题和简答题。

## 8.2 给服务器加一块数据盘 { #82 }

学校给星火服务器加了一块 10 GB 的数据盘，就是上面 `lsblk` 里的 sdb。要让它可用，分五步：**分区 → 格式化 → 建挂载点 → 挂载 → 写入 fstab**。

!!! danger "小心：认准硬盘再动手"
    分区和格式化会**清空**目标硬盘上的所有数据，而且没有回收站。动手前用 `lsblk` 确认三件事：设备名对不对（是 `sdb` 不是 `sda`）、大小是不是新加的那块、`MOUNTPOINTS` 是不是空的。系统盘一旦格式化，系统就没了。

### 8.2.1 分区：`fdisk` { #821 }

`fdisk` 是交互式的分区工具，敲一个字母执行一个操作。修改先保存在内存里，**最后按 `w` 才真正写入硬盘**，中途按 `q` 可以放弃全部修改。

```text
xiaoxu@xinghuo:~$ sudo fdisk /dev/sdb

Welcome to fdisk (util-linux 2.39.3).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
Created a new DOS (MBR) disklabel with disk identifier 0xec897390.

Command (m for help): n
Partition type
   p   primary (0 primary, 0 extended, 4 free)
   e   extended (container for logical partitions)
Select (default p): p
Partition number (1-4, default 1): 
First sector (2048-20971519, default 2048): 
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-20971519, default 20971519): 

Created a new partition 1 of type 'Linux' and of size 10 GiB.

Command (m for help): p
Disk /dev/sdb: 10 GiB, 10737418240 bytes, 20971520 sectors
Disk model: QEMU HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0xec897390

Device     Boot Start      End  Sectors Size Id Type
/dev/sdb1        2048 20971519 20969472  10G 83 Linux

Command (m for help): w
The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.

xiaoxu@xinghuo:~$ lsblk /dev/sdb
NAME   MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0  10G  0 disk 
└─sdb1   8:17   0  10G  0 part 
```

一共只敲了 4 个字母：`n` 新建分区 → `p` 主分区 → 三次直接回车（编号、起点、终点都用默认值，即整块盘做一个分区）→ `p` 打印看看 → `w` 写入。想分成多个区，在 `Last sector` 处输入大小，如 `+4G`。

`fdisk` 常用命令：`m` 帮助、`n` 新建、`d` 删除、`p` 打印分区表、`w` 保存退出、`q` 不保存退出。

!!! note "MBR 和 GPT"
    上面 fdisk 自动建的是 DOS（MBR）分区表，最多 4 个主分区，单个硬盘最大 2 TB。超过 2 TB 的硬盘要用 GPT 分区表：在 fdisk 里先按 `g` 建 GPT 分区表，再按 `n` 分区。新服务器、大硬盘一般都用 GPT。

### 8.2.2 格式化：`mkfs` { #822 }

分区没格式化之前，挂载会失败：

```text
xiaoxu@xinghuo:~$ sudo mkdir /data
xiaoxu@xinghuo:~$ sudo mount /dev/sdb1 /data
mount: /data: wrong fs type, bad option, bad superblock on /dev/sdb1, missing codepage or helper program, or other error.
       dmesg(1) may have more information after failed mount system call.
```

用 `mkfs.ext4` 把它格式化成 ext4（make file system）：

```text
xiaoxu@xinghuo:~$ sudo mkfs.ext4 /dev/sdb1
mke2fs 1.47.0 (5-Feb-2023)
Discarding device blocks: done                            
Creating filesystem with 2621184 4k blocks and 655360 inodes
Filesystem UUID: c6f93471-7e32-4554-8b87-18dacfac324b
Superblock backups stored on blocks: 
	32768, 98304, 163840, 229376, 294912, 819200, 884736, 1605632

Allocating group tables: done                            
Writing inode tables: done                            
Creating journal (16384 blocks): done
Writing superblocks and filesystem accounting information: done
```

`Filesystem UUID` 是这个文件系统的“身份证号”，下面写 fstab 时要用。格式化成 xfs 用 `mkfs.xfs`。

### 8.2.3 挂载：`mount` 和 `umount` { #823 }

```text
xiaoxu@xinghuo:~$ sudo mount /dev/sdb1 /data
xiaoxu@xinghuo:~$ df -h /data
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1       9.8G   24K  9.3G   1% /data
xiaoxu@xinghuo:~$ ls -l /data
total 16
drwx------ 2 root root 16384 Nov  1 14:27 lost+found
xiaoxu@xinghuo:~$ sudo chown xiaoxu:xiaoxu /data
```

10 GB 的硬盘格式化后显示 9.8G，一部分空间被文件系统自己的“货架”占用了，这很正常。`lost+found` 是 ext4 自动建的目录，用来存放磁盘检查时找回的文件碎片，不要删。挂载点属于 root，用 `chown` 把它交给小许，以后往里面放模型就不用 sudo 了。

`sudo umount /data` 卸载（注意是 `umount`，没有字母 n）。如果有程序正在使用这个目录（包括有终端 `cd` 在里面），会提示 `target is busy`，先退出那个目录或结束相关程序。

### 8.2.4 开机自动挂载：`/etc/fstab` { #824 }

`mount` 命令挂载的分区，重启后就没了。要开机自动挂载，写进 [**fstab**](../../appendix/glossary.md#g-fstab "文件 /etc/fstab，记录开机时自动挂载哪些分区、挂到哪里，每行 6 个字段"){ .term }（file system table）。先用 `blkid` 查到分区的 UUID：

```text
xiaoxu@xinghuo:~$ sudo blkid /dev/sdb1
/dev/sdb1: UUID="c6f93471-7e32-4554-8b87-18dacfac324b" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="ec897390-01"
```

备份 fstab，再在末尾加一行（用 `sudo vim /etc/fstab`，或像下面这样用 `tee -a` 追加）：

```text
xiaoxu@xinghuo:~$ sudo cp /etc/fstab /etc/fstab.bak
xiaoxu@xinghuo:~$ echo "UUID=c6f93471-7e32-4554-8b87-18dacfac324b  /data  ext4  defaults,nofail  0  2" | sudo tee -a /etc/fstab
xiaoxu@xinghuo:~$ cat /etc/fstab
LABEL=cloudimg-rootfs	/	 ext4	discard,commit=30,errors=remount-ro	0 1
LABEL=BOOT	/boot	ext4	defaults	0 2
LABEL=UEFI	/boot/efi	vfat	umask=0077	0 1
UUID=c6f93471-7e32-4554-8b87-18dacfac324b  /data  ext4  defaults,nofail  0  2
```

每行 6 个字段：

| 字段 | 例子 | 含义 |
|---|---|---|
| 1 设备 | `UUID=c6f9…` | 挂哪个分区。**推荐用 UUID**：加减硬盘后 sdb 可能变成 sdc，UUID 不会变 |
| 2 挂载点 | `/data` | 挂到哪里 |
| 3 类型 | `ext4` | 文件系统类型 |
| 4 选项 | `defaults,nofail` | `defaults` 是常用默认值；`nofail` 表示这块盘坏了或不在时**照样开机** |
| 5 dump | `0` | 是否用老式 dump 工具备份，填 0 |
| 6 检查顺序 | `2` | 开机时磁盘检查的顺序：根目录填 1，其他填 2，不检查填 0 |

**写完一定要检查，再重启**：

```text
xiaoxu@xinghuo:~$ sudo systemctl daemon-reload
xiaoxu@xinghuo:~$ sudo findmnt --verify
Success, no errors or warnings detected
xiaoxu@xinghuo:~$ sudo umount /data
xiaoxu@xinghuo:~$ sudo mount -a
xiaoxu@xinghuo:~$ df -h /data
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1       9.8G   24K  9.3G   1% /data
```

`findmnt --verify` 检查 fstab 的语法和设备是否存在；`mount -a` 按 fstab 挂载所有还没挂上的分区，能挂上，说明这一行写对了。（`daemon-reload` 让 systemd 重新读取 fstab，不做的话 `findmnt` 会给出一条提醒。）

如果 UUID 抄错了一位，这两个命令会立刻报错：

```text
xiaoxu@xinghuo:~$ sudo mount -a
mount: /data2: can't find UUID=c6f93471-7e32-4554-8b87-18dacfac3240.
xiaoxu@xinghuo:~$ sudo findmnt --verify
/data2
   [E] unreachable on boot required target: No such file or directory
   [E] unreachable on boot required source: UUID=c6f93471-7e32-4554-8b87-18dacfac3240

0 parse errors, 2 errors, 1 warning
```

!!! danger "小心：fstab 写错可能开不了机"
    fstab 里的分区挂载失败，而又没有加 `nofail`，系统开机时会卡住，进入“紧急模式”（emergency mode），只能在控制台修。所以：**改前备份，新加的数据盘加 `nofail`，改完用 `findmnt --verify` 和 `mount -a` 检查，没有报错再重启**。万一进了紧急模式，用 root 密码登录（或在虚拟机、云服务器控制台里），`cp /etc/fstab.bak /etc/fstab` 恢复后重启。

最后重启验证（8.3 节的 LVM 做完后，编者一起重启测试了，结果见 8.3.3 节）。

!!! tip "用 WSL 的同学：文件模拟磁盘"
    WSL 里不能真的加硬盘，可以用一个大文件当硬盘练习，命令和真硬盘几乎一样：

    ```text
    xiaoxu@xinghuo:~$ fallocate -l 2G ~/disk.img
    xiaoxu@xinghuo:~$ mkfs.ext4 ~/disk.img
    mke2fs 1.47.0 (5-Feb-2023)
    Discarding device blocks: done
    Creating filesystem with 524288 4k blocks and 131072 inodes
    ……
    xiaoxu@xinghuo:~$ sudo mkdir -p /data
    xiaoxu@xinghuo:~$ sudo mount -o loop ~/disk.img /data
    xiaoxu@xinghuo:~$ df -h /data
    Filesystem      Size  Used Avail Use% Mounted on
    /dev/loop0      2.0G   24K  1.8G   1% /data
    ```

    `fallocate -l 2G` 建一个 2 GB 的文件；`mkfs.ext4` 直接把这个文件格式化（跳过了分区）；`mount -o loop` 让系统把文件当成一块硬盘（loop 设备 `/dev/loop0`）挂载。写进 fstab 的那一行是 `/home/xiaoxu/disk.img  /data  ext4  loop,nofail  0  0`（把 xiaoxu 换成你的用户名）。

## 8.3 LVM：不停机扩容 { #83 }

### 8.3.1 为什么要 LVM { #831 }

普通分区的大小在分区时就定死了。模型越来越大，`/models` 满了怎么办？只能再加一块盘，挂到另一个目录，把文件拆开放，很不方便。

[**LVM**](../../appendix/glossary.md#g-LVM "逻辑卷管理，把多块硬盘（物理卷）合成卷组，再从中划分可随时扩容的逻辑卷"){ .term }（Logical Volume Manager，逻辑卷管理）在硬盘和文件系统之间加了一层“资源池”：

```mermaid
flowchart BT
  sdc["/dev/sdc<br/>10G"] --> PV1["物理卷 PV<br/>/dev/sdc"]
  sdd["/dev/sdd<br/>5G（后来加的）"] --> PV2["物理卷 PV<br/>/dev/sdd"]
  PV1 --> VG["卷组 VG：vg_ai<br/>容量 = 各 PV 之和"]
  PV2 --> VG
  VG --> LV["逻辑卷 LV：lv_models<br/>可以随时扩大"]
  LV --> FS["ext4 文件系统<br/>挂载到 /models"]
```

| 层 | 是什么 | 比喻 | 命令前缀 |
|---|---|---|---|
| 物理卷（PV） | 交给 LVM 管理的硬盘或分区 | 一桶桶的水 | `pv` |
| 卷组（VG） | 把多个物理卷合起来的大池子 | 倒进一个大水池 | `vg` |
| 逻辑卷（LV） | 从卷组里划出来、当作“分区”使用的一块 | 从水池里接出的一杯 | `lv` |

逻辑卷用起来和普通分区一样（格式化、挂载），区别是：卷组还有剩余空间，逻辑卷就能**在线扩大**，不用卸载、不用停服务；卷组不够了，再加一块硬盘进来就行。openEuler 安装时默认就把系统装在 LVM 上。

### 8.3.2 创建逻辑卷 { #832 }

学校又给加了一块 10 GB 的盘（sdc），专门放模型。这次不分区，整块交给 LVM：

```text
xiaoxu@xinghuo:~$ sudo pvcreate /dev/sdc
  Physical volume "/dev/sdc" successfully created.
xiaoxu@xinghuo:~$ sudo vgcreate vg_ai /dev/sdc
  Volume group "vg_ai" successfully created
xiaoxu@xinghuo:~$ sudo lvcreate -n lv_models -L 6G vg_ai
  Logical volume "lv_models" created.
xiaoxu@xinghuo:~$ sudo pvs; sudo vgs; sudo lvs
  PV         VG    Fmt  Attr PSize   PFree 
  /dev/sdc   vg_ai lvm2 a--  <10.00g <4.00g
  VG    #PV #LV #SN Attr   VSize   VFree 
  vg_ai   1   1   0 wz--n- <10.00g <4.00g
  LV        VG    Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_models vg_ai -wi-a----- 6.00g                                                    
```

三条命令对应三层：`pvcreate` 把 sdc 变成物理卷，`vgcreate` 用它建卷组 `vg_ai`，`lvcreate` 从卷组里划出 6 GB 的逻辑卷 `lv_models`（`-n` 名字，`-L` 大小）。`pvs`、`vgs`、`lvs` 分别查看三层，`VFree` 是卷组剩余的空间：还有约 4 GB 没分出去，留着以后扩容。

逻辑卷的设备文件是 `/dev/卷组名/逻辑卷名`，格式化、挂载和普通分区一样：

```text
xiaoxu@xinghuo:~$ sudo mkfs.ext4 -q /dev/vg_ai/lv_models
xiaoxu@xinghuo:~$ sudo mkdir /models
xiaoxu@xinghuo:~$ sudo mount /dev/vg_ai/lv_models /models
xiaoxu@xinghuo:~$ sudo chown xiaoxu:xiaoxu /models
xiaoxu@xinghuo:~$ df -h /models
Filesystem                   Size  Used Avail Use% Mounted on
/dev/mapper/vg_ai-lv_models  5.9G   24K  5.6G   1% /models
xiaoxu@xinghuo:~$ lsblk /dev/sdc
NAME              MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdc                 8:32   0  10G  0 disk 
└─vg_ai-lv_models 252:0    0   6G  0 lvm  /models
```

`df` 里显示的 `/dev/mapper/vg_ai-lv_models` 和 `/dev/vg_ai/lv_models` 是同一个东西的两个名字。写进 fstab 的一行是：`/dev/vg_ai/lv_models  /models  ext4  defaults,nofail  0  2`（逻辑卷的名字不会变，可以直接用名字）。

### 8.3.3 在线扩容 { #833 }

小周往 `/models` 里放了一个 5 GB 多的大模型，空间用到了 93%：

```text
xiaoxu@xinghuo:~$ df -h /models
Filesystem                   Size  Used Avail Use% Mounted on
/dev/mapper/vg_ai-lv_models  5.9G  5.1G  437M  93% /models
```

卷组里还有 4 GB 空余，一条命令扩大 3 GB，**模型文件在用、应用在跑都不受影响**：

```text
xiaoxu@xinghuo:~$ sudo lvextend -r -L +3G /dev/vg_ai/lv_models
  Size of logical volume vg_ai/lv_models changed from 6.00 GiB (1536 extents) to 9.00 GiB (2304 extents).
  Logical volume vg_ai/lv_models successfully resized.
resize2fs 1.47.0 (5-Feb-2023)
Filesystem at /dev/mapper/vg_ai-lv_models is mounted on /models; on-line resizing required
old_desc_blocks = 1, new_desc_blocks = 2
The filesystem on /dev/mapper/vg_ai-lv_models is now 2359296 (4k) blocks long.

xiaoxu@xinghuo:~$ df -h /models
Filesystem                   Size  Used Avail Use% Mounted on
/dev/mapper/vg_ai-lv_models  8.8G  5.1G  3.3G  61% /models
```

`-L +3G` 表示增加 3 GB（写 `-L 9G` 表示扩到 9 GB）；`-r` 表示顺便把上面的文件系统也扩大（resize），输出里的 `resize2fs ... on-line resizing` 就是它在做这件事。**忘了 `-r` 是最常见的错误**：逻辑卷变大了，`df` 却不变，这时补一条 `sudo resize2fs /dev/vg_ai/lv_models` 即可。

卷组用完了怎么办？加一块新硬盘（sdd，5 GB），用 `vgextend` 把它加进卷组，再扩：

```text
xiaoxu@xinghuo:~$ sudo pvcreate /dev/sdd
  Physical volume "/dev/sdd" successfully created.
xiaoxu@xinghuo:~$ sudo vgextend vg_ai /dev/sdd
  Volume group "vg_ai" successfully extended
xiaoxu@xinghuo:~$ sudo vgs
  VG    #PV #LV #SN Attr   VSize  VFree
  vg_ai   2   1   0 wz--n- 14.99g 5.99g
xiaoxu@xinghuo:~$ sudo lvextend -r -l +100%FREE /dev/vg_ai/lv_models
  Size of logical volume vg_ai/lv_models changed from 9.00 GiB (2304 extents) to 14.99 GiB (3838 extents).
  Logical volume vg_ai/lv_models successfully resized.
……
xiaoxu@xinghuo:~$ df -h /models
Filesystem                   Size  Used Avail Use% Mounted on
/dev/mapper/vg_ai-lv_models   15G  5.1G  9.0G  37% /models
xiaoxu@xinghuo:~$ lsblk /dev/sdc /dev/sdd
NAME              MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdc                 8:32   0  10G  0 disk 
└─vg_ai-lv_models 252:0    0  15G  0 lvm  /models
sdd                 8:48   0   5G  0 disk 
└─vg_ai-lv_models 252:0    0  15G  0 lvm  /models
```

`-l +100%FREE`（小写 l）表示把卷组剩下的空间全部加上。现在 `/models` 是一个 15 GB 的目录，实际横跨了两块硬盘，用的人感觉不到。编者的这台服务器是云上的虚拟机，sdc、sdd 都是在系统运行中“热插”上去的，整个过程应用没有停过一秒。

把 `/data` 和 `/models` 都写进 fstab 后，重启验证：

```text
xiaoxu@xinghuo:~$ sudo reboot
……（重新登录）
xiaoxu@xinghuo:~$ df -h /data /models
Filesystem                   Size  Used Avail Use% Mounted on
/dev/sdb1                    9.8G   24K  9.3G   1% /data
/dev/mapper/vg_ai-lv_models   15G  5.1G  9.0G  37% /models
xiaoxu@xinghuo:~$ swapon --show
NAME      TYPE SIZE USED PRIO
/swapfile file   2G   0B   -2
```

!!! note "openEuler 怎么做"
    LVM 的命令在 openEuler 上完全相同。openEuler 默认用 xfs 文件系统，`lvextend -r` 会自动调用 `xfs_growfs` 扩大 xfs；不加 `-r` 时，xfs 要手动运行 `sudo xfs_growfs /挂载点`（注意参数是挂载点，不是设备名）。xfs 只能扩大不能缩小。

!!! cert "证书考点 · HCIA-openEuler · 存储管理"
    硬盘设备命名、`fdisk` 分区、`mkfs` 格式化、`mount`/`umount`、`/etc/fstab` 的 6 个字段、`df`/`du`，以及 LVM 的 PV、VG、LV 三层概念和 `pvcreate`、`vgcreate`、`lvcreate`、`vgextend`、`lvextend` 在线扩容，属于“存储与网络—存储管理”部分。详见[证书考点对照](../../certificate.md)。

## 8.4 谁占了我的硬盘 { #84 }

### 8.4.1 `df` 找哪块盘满了，`du` 找哪个目录大 { #841 }

硬盘满了，先用 `df -h` 看是哪个分区满了，再用 `du`（disk usage）一层层往下找。随书的 `labs/ch08/make_bloat.sh` 在 `~/xinghuo` 下布置了一个“塞满了”的现场（约 1.3 GB），下面就在这个现场里找：

```text
xiaoxu@xinghuo:~$ du -sh ~/xinghuo
1.3G	/home/xiaoxu/xinghuo
xiaoxu@xinghuo:~$ du -h --max-depth=1 ~/xinghuo | sort -h
4.0K	/home/xiaoxu/xinghuo/docs
54M	/home/xiaoxu/xinghuo/data
91M	/home/xiaoxu/xinghuo/cache
469M	/home/xiaoxu/xinghuo/logs
721M	/home/xiaoxu/xinghuo/checkpoints
1.3G	/home/xiaoxu/xinghuo
```

| 命令 | 作用 |
|---|---|
| `du -sh 目录` | 这个目录一共多大（s = summary 只给总数） |
| `du -h --max-depth=1 目录` | 只往下看一层，每个子目录多大 |
| `\| sort -h` | 按大小排序（`-h` 能看懂 K、M、G） |

一眼就看出：检查点（checkpoints）721 MB，日志（logs）469 MB。想直接看最大的几个文件和目录：

```text
xiaoxu@xinghuo:~/xinghuo$ du -ah . | sort -rh | head -8
1.3G	.
721M	./checkpoints
469M	./logs
420M	./logs/debug-dump.log
91M	./cache/pip
91M	./cache
90M	./cache/pip/torch-cache.bin
60M	./checkpoints/epoch_12.pt
```

`-a` 把文件也列出来，`sort -rh` 从大到小，`head -8` 取前 8 个。

### 8.4.2 `find` 找大文件、旧文件 { #842 }

第 3 章学过的 `find` 能按大小和时间找：

```text
xiaoxu@xinghuo:~$ find ~ -type f -size +100M -exec ls -lh {} \;
-rw-rw-r-- 1 xiaoxu xiaoxu 420M Sep 17 14:31 /home/xiaoxu/xinghuo/logs/debug-dump.log
xiaoxu@xinghuo:~$ find ~/xinghuo -name "*.pt" -mtime +30 | sort
/home/xiaoxu/xinghuo/checkpoints/epoch_01.pt
/home/xiaoxu/xinghuo/checkpoints/epoch_02.pt
……
/home/xiaoxu/xinghuo/checkpoints/epoch_08.pt
```

`-size +100M` 大于 100 MB，`-mtime +30` 30 天以前修改过的。`debug-dump.log` 是一个半月前打开调试时留下的，420 MB；前 8 个检查点也是一个月前的，训练早就结束了。

### 8.4.3 安全地清理 { #843 }

和组里确认过以后再删。几个原则：

- **先看清再删**：先运行不带 `-delete` 的 `find`，确认列出的正是要删的，再加 `-delete`；
- **日志清空用 `>`，不要 `rm`**：正在被程序写的日志，`rm` 掉以后空间不会释放（见下面的“坑”），用 `> 文件名` 清空内容最稳妥；
- 系统自己的东西用系统的办法清：

| 要清理的 | 命令 |
|---|---|
| systemd 日志 | `sudo journalctl --disk-usage` 看占了多少，`sudo journalctl --vacuum-size=100M` 只保留 100 MB |
| apt 下载的安装包缓存 | `sudo apt clean` |
| 不再需要的依赖包 | `sudo apt autoremove`（第 6 章） |
| pip 缓存 | `pip cache purge` |

```text
xiaoxu@xinghuo:~$ find ~/xinghuo -name "*.pt" -mtime +30 -delete
xiaoxu@xinghuo:~$ du -sh ~/xinghuo/checkpoints
241M	/home/xiaoxu/xinghuo/checkpoints
xiaoxu@xinghuo:~$ > ~/xinghuo/logs/debug-dump.log
xiaoxu@xinghuo:~$ du -sh ~/xinghuo
432M	/home/xiaoxu/xinghuo
```

从 1.3 GB 降到了 432 MB。

**一个常见的坑：删了文件，空间却没释放。** 如果文件正被某个程序打开（比如正在写的日志），`rm` 只是把文件名删了，程序手里还拿着它，空间要等程序关闭文件才释放。用 `lsof +L1` 能找到这种“已删除但还开着”的文件：

```text
xiaoxu@xinghuo:~$ df -h /data
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1       9.8G  2.1G  7.3G  22% /data
xiaoxu@xinghuo:~$ rm /data/big.log
xiaoxu@xinghuo:~$ df -h /data
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1       9.8G  2.1G  7.3G  22% /data
xiaoxu@xinghuo:~$ sudo lsof +L1
COMMAND  PID   USER   FD   TYPE DEVICE   SIZE/OFF NLINK NODE NAME
tail    2492 xiaoxu    3r   REG   8,17 2147483648     0   12 /data/big.log (deleted)
```

2 GB 的 `big.log` 删了，`df` 却纹丝不动，因为 `tail` 进程（PID 2492）还开着它。结束这个进程（或重启它所属的服务）后，空间立刻回来了。这也是为什么清理日志要用 `>` 清空而不是 `rm`。

## 8.5 系统监控：给服务器把脉 { #85 }

服务器变慢，原因不外乎三个：**CPU 忙不过来、内存不够、硬盘读写太慢**。下面逐个学会看。

### 8.5.1 负载：`uptime` 和 load average { #851 }

```text
xiaoxu@xinghuo:~$ uptime
 14:34:25 up 8 min,  1 user,  load average: 1.66, 1.23, 0.70
xiaoxu@xinghuo:~$ nproc
4
```

[**平均负载**](../../appendix/glossary.md#g-平均负载 "最近 1、5、15 分钟内正在运行和等待 CPU、等待硬盘的进程数的平均值，要和 CPU 核心数比较"){ .term }（load average）的三个数，是最近 **1 分钟、5 分钟、15 分钟**里，平均有多少个进程在“干活或排队”（包括正在用 CPU 的、等着用 CPU 的，以及在等硬盘的 D 状态进程）。它要和 CPU 核心数（`nproc`）一起看：

| load 与核心数相比 | 意思 | 比喻（4 个收银台） |
|---|---|---|
| 小于核心数 | CPU 有空闲 | 收银台有空着的 |
| 约等于核心数 | 满负荷 | 每个收银台都有人，没人排队 |
| 明显大于核心数 | 有进程在排队，系统变慢 | 每个收银台后面都排起了队 |

三个数一起看还能看出趋势：1 分钟的比 15 分钟的大，说明负载在上升；反过来就是在下降。上面这个例子是刚运行了两个吃 CPU 的任务，1 分钟负载（1.66）已经升起来，15 分钟的（0.70）还没跟上。

下面的动画可以调整任务的数量，看负载、CPU 和内存怎样变化。

<iframe class="sim-frame" src="../../sims/load-dash/main.html" height="920" loading="lazy" title="负载仪表盘"></iframe>

动画：负载仪表盘。调整吃 CPU、吃内存、读写硬盘三类任务的数量，看 load average 曲线、各 CPU 核心、内存和 swap 的变化（示意模型，时间加速 30 倍）。
{ .sim-caption }

### 8.5.2 CPU：`top` 的 `%Cpu(s)` 一行 { #852 }

第 7 章学过 `top`。判断 CPU，看第三行，再看进程列表最上面是谁：

```text
xiaoxu@xinghuo:~$ top -b -n1 | head -10
top - 14:34:26 up 8 min,  1 user,  load average: 1.66, 1.23, 0.70
Tasks: 140 total,   3 running, 137 sleeping,   0 stopped,   0 zombie
%Cpu(s): 56.9 us,  8.1 sy,  0.0 ni, 35.0 id,  0.0 wa,  0.0 hi,  0.0 si,  0.0 st 
MiB Mem :   2907.2 total,   2365.4 free,    431.2 used,    378.2 buff/cache     
MiB Swap:   2048.0 total,   2048.0 free,      0.0 used.   2476.0 avail Mem 

    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   2756 xiaoxu    20   0   11324   3368   2832 R  66.7   0.1   1:15.81 sha256s+
   2757 xiaoxu    20   0   11324   3372   2828 R  66.7   0.1   1:15.84 sha256s+
```

| 字段 | 含义 | 偏高说明 |
|---|---|---|
| `us` | 用户程序用的 CPU | 有程序在大量计算（训练、死循环） |
| `sy` | 系统内核用的 CPU | 大量系统调用、网络或磁盘操作 |
| `id` | 空闲 | 越低越忙 |
| `wa` | 等待硬盘读写（iowait） | **硬盘是瓶颈**（8.5.4 节） |
| `st` | 被虚拟化平台“偷走”的 | 云服务器所在的宿主机太忙 |

这里两个 `sha256s+`（sha256sum，名字太长被截断了）各占一个核心，4 核的 CPU 一共用了一半多（us 56.9%）。这就是实验 8-3 里“捣乱脚本”制造的 CPU 问题。

### 8.5.3 内存：`free -h` { #853 }

```text
xiaoxu@xinghuo:~$ free -h
               total        used        free      shared  buff/cache   available
Mem:           2.8Gi       423Mi       2.3Gi       992Ki       360Mi       2.4Gi
Swap:          2.0Gi          0B       2.0Gi
```

| 列 | 含义 |
|---|---|
| `total` | 内存总量 |
| `used` | 程序正在用的 |
| `free` | 完全没人用的 |
| `buff/cache` | 系统拿来做**缓存**的（最近读过的文件放在内存里，下次读更快） |
| `available` | **真正还能给程序用的**：free 加上可以随时让出来的缓存 |

**判断内存够不够，看 `available`，不要看 `free`。** Linux 会尽量把空闲内存拿去做缓存（“空着也是浪费”），所以服务器跑久了，`free` 往往很小，这是正常的；程序需要时，缓存会马上让出来。只有 `available` 很小、而且 swap 的 `used` 在增加时，才是真的内存不够。

下面是“捣乱脚本”占住约 1 GB 内存时的样子：

```text
xiaoxu@xinghuo:~$ free -h
               total        used        free      shared  buff/cache   available
Mem:           2.8Gi       1.4Gi       1.3Gi       992Ki       378Mi       1.5Gi
Swap:          2.0Gi          0B       2.0Gi
xiaoxu@xinghuo:~$ top -b -n1 -o %MEM | sed -n "7,9p"
    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   2837 xiaoxu    20   0 1010608 979.0m   6452 S   0.0  33.7   0:10.21 python3
    400 root      rt   0  354664  27596   8768 S   0.0   0.9   0:02.65 multipa+
```

`used` 从 423 MB 涨到 1.4 GB，`available` 从 2.4 GB 降到 1.5 GB；`top -o %MEM` 按内存排序，第一名是一个 python3，`RES`（实际占用的物理内存）979 MB，占总内存的 33.7%。

**交换空间（swap）**：[**交换空间**](../../appendix/glossary.md#g-交换空间 "内存不够时临时借用的硬盘空间，比内存慢得多，大量使用说明内存不足"){ .term }是内存不够时临时借用的硬盘空间。硬盘比内存慢成百上千倍，一旦大量用 swap，系统就会卡得厉害。如果连 swap 也用完，内核会启动 **OOM Killer**（Out Of Memory 杀手），挑一个占内存最多的进程强行结束，日志里会出现 `Out of memory: Killed process ...`（用 `sudo journalctl -k | grep -i "out of memory"` 查）。

### 8.5.4 硬盘读写：`vmstat` 和 `iostat` { #854 }

`vmstat 1 4` 每秒输出一行，共 4 行，把 CPU、内存、硬盘放在一起看。下面是“捣乱脚本”在疯狂写硬盘时：

```text
xiaoxu@xinghuo:~$ vmstat 1 4
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
 2  0      0 2418712  70980 316524    0    0   497  4009 1545    1 19  8 72  1  0  0
 0  1      0 2418712  70980 316524    0    0     0 106496  604  248  0  5 77 18  0  0
 0  1      0 2418712  70980 316524    0    0     0 106496  576  234  0  5 77 19  0  0
 0  1      0 2418712  70980 316524    0    0     0 104452  607  237  0  5 76 18  0  0
```

| 列 | 含义 |
|---|---|
| `r` | 在运行或等 CPU 的进程数（长期大于核心数 → CPU 不够） |
| `b` | 在等硬盘的进程数（D 状态） |
| `si`、`so` | 每秒从 swap 换入、换出多少（不为 0 → 内存不够） |
| `bi`、`bo` | 每秒从硬盘读入、写出多少 KB |
| `us`、`sy`、`id`、`wa` | 同 `top` |

第一行是开机以来的平均值，从第二行开始看：`b` 为 1（一个进程在等硬盘），`bo` 每秒写出约 100 MB，`wa` 18%，而 `us` 是 0。**CPU 闲着，大家在等硬盘**。此时 `top` 里能看到写硬盘的 `dd` 进程，状态是 `D`：

```text
    PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
   2997 xiaoxu    20   0    7188   3028   1888 D  19.0   0.1   0:01.51 dd
```

想知道是哪块硬盘忙，用 `iostat -x`（要先 `sudo apt install sysstat`）：

```text
xiaoxu@xinghuo:~$ iostat -x sda 2 2
……
Device            r/s     rkB/s   rrqm/s  %rrqm r_await rareq-sz     w/s     wkB/s   wrqm/s  %wrqm w_await wareq-sz ……  aqu-sz  %util
sda              0.00      0.00     0.00   0.00    0.00     0.00  249.00 127488.00     0.00   0.00    5.98   512.00 ……    1.49  73.50
```

看最后一列 `%util`（硬盘忙碌的时间比例）：73.5%，接近 100% 就说明这块盘忙不过来了；`wkB/s` 每秒写了约 124 MB。（输出很宽，中间的列用 `……` 省略了。）

### 8.5.5 `/proc`：系统的“仪表盘” { #855 }

上面这些命令的数据，其实都来自 `/proc` 目录。它不在硬盘上，是内核实时生成的“文件”（第 3 章“一切皆文件”）：

```text
xiaoxu@xinghuo:~$ cat /proc/loadavg
1.00 1.06 0.59 1/158 2620
xiaoxu@xinghuo:~$ grep -m1 "model name" /proc/cpuinfo
model name	: QEMU Virtual CPU version 2.5+
xiaoxu@xinghuo:~$ head -3 /proc/meminfo
MemTotal:        2976972 kB
MemFree:         2447772 kB
MemAvailable:    2543376 kB
```

`/proc/loadavg` 就是 `uptime` 的负载，`/proc/cpuinfo` 是 CPU 信息（这台是云平台虚拟出来的 CPU），`/proc/meminfo` 是 `free` 的数据来源。每个进程在 `/proc` 下还有一个以 PID 命名的目录。

!!! warning "考点"
    load average 三个数的含义及与 CPU 核心数的比较、`top` 中 us/sy/id/wa 的含义、`free` 中 free 与 available 的区别、swap 的作用、`df` 与 `du` 的区别，是闭卷常考内容。

## 8.6 系统调优入门 { #86 }

### 8.6.1 排查顺序 { #861 }

服务器变慢时，按这个顺序“把脉”，一般几分钟就能找到方向：

| 步骤 | 命令 | 看什么 | 指向 |
|---|---|---|---|
| ① | `uptime` | load 和核心数比 | 是不是真的忙 |
| ② | `top` | `us` 高、某进程 %CPU 高 | **CPU**：找到那个进程，判断该不该结束 |
| ③ | `free -h` | `available` 小、swap `used` 增加 | **内存**：按 `M` 找占内存最多的进程 |
| ④ | `top` / `vmstat` | `wa` 高、`b` 不为 0、有 `D` 状态进程 | **硬盘读写**：用 `iostat -x` 看哪块盘 |
| ⑤ | `df -h` | 某分区接近 100% | **空间**：用 `du`、`find` 找大文件 |

### 8.6.2 常见的优化 { #862 }

**① 关掉不用的服务。** 每个服务都占内存，有的还定时占 CPU。`systemctl list-units --type=service --state=running` 看看都在跑什么，确认没用的 `sudo systemctl disable --now 服务名`。

**② 内存紧张时加 swap。** 云服务器常常默认没有 swap。用一个文件做 swap：

```text
xiaoxu@xinghuo:~$ sudo fallocate -l 2G /swapfile
xiaoxu@xinghuo:~$ sudo chmod 600 /swapfile
xiaoxu@xinghuo:~$ sudo mkswap /swapfile
Setting up swapspace version 1, size = 2 GiB (2147479552 bytes)
no label, UUID=e6e76985-09f6-45a4-bbcb-ea5ab916b6ba
xiaoxu@xinghuo:~$ sudo swapon /swapfile
xiaoxu@xinghuo:~$ swapon --show
NAME      TYPE SIZE USED PRIO
/swapfile file   2G   0B   -2
xiaoxu@xinghuo:~$ echo "/swapfile  none  swap  sw  0  0" | sudo tee -a /etc/fstab
```

`chmod 600` 是因为 swap 里可能有其他程序的内存内容，不能让别人读；最后一行写进 fstab，开机自动启用。swap 只是“救急”，能防止内存一满就被 OOM Killer 结束进程，但不能代替真正的内存：长期大量使用 swap，就该加内存或者优化程序了。

**③ 日志轮转，防止日志塞满硬盘。** 情景导入里的“硬盘满了”，常见元凶就是越写越大的日志。[**日志轮转**](../../appendix/glossary.md#g-日志轮转 "按时间或大小把日志文件改名、压缩、删除旧的，防止日志塞满硬盘，Linux 用 logrotate 完成"){ .term }定期把日志改名存档、压缩，删除太旧的。Ubuntu 用 `logrotate` 完成，系统每天自动运行一次，配置在 `/etc/logrotate.d/`，nginx、apt 这些软件装好时都放了自己的配置。给情感分析应用的日志也写一个：

```text
xiaoxu@xinghuo:~$ cat /etc/logrotate.d/xinghuo
/home/xiaoxu/xinghuo/logs/app.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
    su xiaoxu xiaoxu
}
```

| 选项 | 含义 |
|---|---|
| `daily` | 每天轮转一次（还有 `weekly`、`monthly`，或 `size 100M` 按大小） |
| `rotate 7` | 只保留 7 份旧日志，更早的删除 |
| `compress`、`delaycompress` | 旧日志压缩成 `.gz`；最近的一份先不压缩，方便查看 |
| `missingok`、`notifempty` | 文件不存在不报错；文件是空的就不轮转 |
| `copytruncate` | 先复制一份再清空原文件，正在写日志的程序不用重启 |
| `su xiaoxu xiaoxu` | 以 xiaoxu 的身份处理（日志在普通用户的目录里时需要） |

用 `-f` 强制执行一次，看看效果：

```text
xiaoxu@xinghuo:~$ ls -lh ~/xinghuo/logs
total 11M
-rw-rw-r-- 1 xiaoxu xiaoxu 11M Nov  1 14:36 app.log
xiaoxu@xinghuo:~$ sudo logrotate -f /etc/logrotate.d/xinghuo
xiaoxu@xinghuo:~$ ls -lh ~/xinghuo/logs
total 11M
-rw-rw-r-- 1 xiaoxu xiaoxu   0 Nov  1 14:36 app.log
-rw-rw-r-- 1 xiaoxu xiaoxu 11M Nov  1 14:36 app.log.1
xiaoxu@xinghuo:~$ echo more >> ~/xinghuo/logs/app.log
xiaoxu@xinghuo:~$ sudo logrotate -f /etc/logrotate.d/xinghuo
xiaoxu@xinghuo:~$ ls -lh ~/xinghuo/logs
total 508K
-rw-rw-r-- 1 xiaoxu xiaoxu    0 Nov  1 14:36 app.log
-rw-rw-r-- 1 xiaoxu xiaoxu    5 Nov  1 14:36 app.log.1
-rw-rw-r-- 1 xiaoxu xiaoxu 501K Nov  1 14:36 app.log.2.gz
```

第一次：`app.log` 被复制成 `app.log.1` 后清空。第二次：原来的 `.1` 变成 `.2` 并被压缩，11 MB 压成了 501 KB（日志文字重复多，压缩效果很好）。以后每天自动这样转一次，最多保留 7 份。

## 8.7 本章常见问题对照 { #87 }

| 现象 | 原因 | 解决 |
|---|---|---|
| `No space left on device` | 分区满了（`df -h` 看 Use%） | `du`、`find` 找大文件清理；或扩容（LVM） |
| `df` 显示还有空间，却报 `No space left on device` | inode（文件编号）用完了：小文件太多 | `df -i` 查看 IUse%，删除大量小文件（如缓存） |
| 删了大文件，`df` 不变 | 文件还被进程打开着 | `sudo lsof +L1` 找到进程，重启它；清日志用 `>` 而不是 `rm` |
| `mount: ... wrong fs type, bad option, bad superblock` | 分区没格式化，或类型写错 | `lsblk -f` 看 FSTYPE；没有就先 `mkfs` |
| `umount: /data: target is busy.` | 有程序或终端在用这个目录 | `cd` 出来；`sudo lsof /data` 找到占用的进程 |
| `mount: ... can't find UUID=...` | fstab 里的 UUID 抄错了 | `sudo blkid` 重新复制 UUID |
| 重启后进入 emergency mode | fstab 有一行挂不上，又没加 `nofail` | 控制台登录后用备份恢复 fstab |
| `lvextend` 成功了，`df` 大小没变 | 没加 `-r`，文件系统没扩 | `sudo resize2fs /dev/卷组/逻辑卷`（xfs 用 `xfs_growfs 挂载点`） |
| 系统很卡，`top` 里 CPU 却不忙 | 在等硬盘（wa 高）或内存不够在用 swap | 看 `wa`、`vmstat` 的 `b`、`si`/`so`，再用 `iostat -x` |
| 进程莫名其妙消失，日志有 `Out of memory` | 内存和 swap 都用完，被 OOM Killer 结束 | 减少同时运行的任务，加内存或 swap |

## 8.8 AI 与 Linux：用 `nvidia-smi` 看 GPU { #88 }

训练大模型的服务器，最贵的是 GPU。学校的 AI 服务器装有 4 块 NVIDIA A40（每块 48 GB 显存）。查看 GPU 用 `nvidia-smi`（装好 NVIDIA 驱动就有，第 6 章 6.10 节），下面是它的输出格式：

!!! note "说明"
    编者编写本章用的服务器没有 GPU，下面的输出是按 `nvidia-smi` 的实际格式整理的**示意**，型号和数值参照学校 A40 服务器的配置；请以你所用服务器上的实际输出为准。

```text
xiaoxu@ai-server:~$ nvidia-smi
+-----------------------------------------------------------------------------------------+
| NVIDIA-SMI 550.127.05             Driver Version: 550.127.05     CUDA Version: 12.4     |
|-----------------------------------------+------------------------+----------------------+
| GPU  Name                 Persistence-M | Bus-Id          Disp.A | Volatile Uncorr. ECC |
| Fan  Temp   Perf          Pwr:Usage/Cap |           Memory-Usage | GPU-Util  Compute M. |
|                                         |                        |               MIG M. |
|=========================================+========================+======================|
|   0  NVIDIA A40                     Off |   00000000:3B:00.0 Off |                    0 |
|  0%   61C    P0            226W /  300W |   20517MiB /  46068MiB |     97%      Default |
|                                         |                        |                  N/A |
+-----------------------------------------+------------------------+----------------------+
|   1  NVIDIA A40                     Off |   00000000:5E:00.0 Off |                    0 |
|  0%   32C    P8             22W /  300W |       4MiB /  46068MiB |      0%      Default |
|                                         |                        |                  N/A |
+-----------------------------------------+------------------------+----------------------+
……（GPU 2、3 省略）

+-----------------------------------------------------------------------------------------+
| Processes:                                                                              |
|  GPU   GI   CI        PID   Type   Process name                              GPU Memory |
|        ID   ID                                                               Usage      |
|=========================================================================================|
|    0   N/A  N/A     38211      C   python3                                     20508MiB |
+-----------------------------------------------------------------------------------------+
```

重点看这几处：

| 位置 | 例子 | 含义 |
|---|---|---|
| 第一行右边 | `CUDA Version: 12.4` | 这个驱动**最高**支持的 CUDA 版本（第 6 章 6.10 节） |
| `Name` | `NVIDIA A40` | GPU 型号，前面的 0、1 是编号 |
| `Memory-Usage` | `20517MiB / 46068MiB` | **显存**用了多少 / 总共多少。模型和数据放不下时会报 `CUDA out of memory` |
| `GPU-Util` | `97%` | GPU 计算单元的忙碌程度，训练时接近 100% 说明 GPU 被充分利用 |
| `Temp`、`Pwr:Usage/Cap` | `61C`、`226W / 300W` | 温度和功耗 |
| `Processes` 表 | PID 38211，python3 | **谁在用哪块 GPU**、用了多少显存 |

几条实用的命令：

- `watch -n 2 nvidia-smi`：每 2 秒刷新一次，按 `Ctrl+C` 退出；训练时开一个 tmux 窗口一直挂着它（第 7 章 7.9 节）；
- `ps -o user,pid,cmd -p 38211`：根据 `Processes` 表里的 PID 查出是哪个用户在跑什么（第 7 章）；
- `CUDA_VISIBLE_DEVICES=1 python3 train.py`：只让程序使用 1 号 GPU，避免几个人都挤在 0 号上（多人共用服务器的基本礼貌）。

GPU-Util 长期很低而显存占着，说明有人启动了程序却没在计算（比如开着的 Jupyter Notebook），可以友好地提醒对方释放。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 8-1 | ★ 必做 | 20 分钟 | 磁盘侦探：用 df、du、find 找出占空间最大的目录和文件，安全清理 |
    | 实验 8-2 | ★ 必做 | 25 分钟 | 挂载一块新磁盘：分区（或文件模拟）、格式化、挂载到 /data，设置开机自动挂载 |
    | 实验 8-3 | ☆ 选做 | 25 分钟 | 找出变慢的原因：运行随书“捣乱脚本”，用 top、free、vmstat、iostat 判断它在吃什么 |

    实验文件在随书源码 `labs/ch08/make_bloat.sh` 和 `labs/app/hog.sh`。运行结果是编者在 Ubuntu 24.04 虚拟机（4 核、3 GB 内存）上实际运行得到的，数值以你的电脑为准。

### 实验 8-1 ★ 磁盘侦探 { #8-1 }

**实验目的**

1. 会用 `df -h` 判断哪个分区满了，用 `du` 逐层找出大目录；
2. 会用 `find` 按大小、修改时间找文件；
3. 能安全地清理文件，理解“删了文件空间不释放”的原因。

**实验环境**：Ubuntu 24.04（WSL、虚拟机、云服务器均可），至少 2 GB 空闲空间（`df -h ~` 查看）。

**实验数据**：随书源码 `labs/ch08/make_bloat.sh`，运行后在 `~/xinghuo` 下生成约 1.3 GB 的文件。

**实验步骤**

第一档 · 跑通：

1. **布置现场。** `bash make_bloat.sh`，然后 `df -h ~` 记下 Use%。
2. **逐层找。**

    ```bash
    du -sh ~/xinghuo
    du -h --max-depth=1 ~/xinghuo | sort -h
    du -ah ~/xinghuo | sort -rh | head -10
    ```

3. **按条件找。**

    ```bash
    find ~ -type f -size +100M -exec ls -lh {} \;
    find ~/xinghuo -name "*.pt" -mtime +30 | sort
    ```

4. **清理。** 先确认再删：`find ~/xinghuo -name "*.pt" -mtime +30 -delete`；清空调试日志：`> ~/xinghuo/logs/debug-dump.log`。再 `du -sh ~/xinghuo`，比较前后。

第二档 · 改一改：

1. 用 `sudo du -sh /var/log /var/cache/apt /usr` 看看系统目录的大小；用 `sudo journalctl --disk-usage` 看 systemd 日志占多少，再用 `sudo journalctl --vacuum-size=50M` 清理。
2. 复现“删了不释放”：`fallocate -l 500M ~/big.log`，另开一个终端运行 `tail -f ~/big.log`；回到第一个终端 `rm ~/big.log`，对比 `rm` 前后 `df -h ~`；运行 `sudo lsof +L1` 找到它；在第二个终端按 `Ctrl+C` 结束 tail，再看 `df -h ~`。

第三档 · 挑战（选做）：写一条命令，找出 `~/xinghuo` 下所有大于 10 MB、且 7 天内没有修改过的文件，按大小从大到小列出（提示：`find` 的 `-size`、`-mtime` 和 `-exec ls -lh`，再接 `sort -k5 -rh`）。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 布置现场后 `du -sh ~/xinghuo` | |
| 最大的两个子目录及大小 | |
| 大于 100 MB 的文件 | |
| 30 天前的检查点有几个 | |
| 清理后 `du -sh ~/xinghuo` | |
| “删了不释放”实验中 `lsof +L1` 找到的进程 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `fallocate failed: No space left on device` | 剩余空间不足 1.3 GB | 改小脚本里的文件大小，或换个空间大的分区 |
| `du` 输出一堆 `Permission denied` | 没有权限进入别人的目录 | 只看自己的目录，或加 `sudo`；也可以 `2>/dev/null` 丢掉报错 |
| `lsof: command not found` | 没装 lsof | `sudo apt install lsof` |

**思考与练习**

1. `df` 和 `du` 都能看空间，它们回答的问题有什么不同？
2. 为什么清理正在写入的日志要用 `> 文件` 而不是 `rm 文件`？

**实验报告要求**：提交记录表，附 `du -h --max-depth=1 ~/xinghuo | sort -h` 清理前后的截图。实验结束后 `rm -rf ~/xinghuo/checkpoints ~/xinghuo/logs/debug-dump.log ~/xinghuo/cache` 释放空间。

### 实验 8-2 ★ 挂载一块新磁盘 { #8-2 }

**实验目的**

1. 会用 `lsblk`、`fdisk`、`mkfs.ext4`、`mount` 把新硬盘变成可用的目录；
2. 会用 UUID 写 `/etc/fstab`，并用 `findmnt --verify`、`mount -a` 检查；
3. 能验证重启后自动挂载。

**实验环境**（二选一）：

- **路线 A：虚拟机或云服务器**。VirtualBox 中关机后在“设置 → 存储”里给虚拟机加一块 2～10 GB 的新虚拟硬盘再开机；云服务器在控制台购买并挂载一块数据盘（很多云平台有免费试用额度）。
- **路线 B：WSL 或不方便加硬盘的同学**。用 8.2 节“文件模拟磁盘”的方法，用 `~/disk.img` 代替新硬盘。

**实验数据**：无。

**实验步骤**

第一档 · 跑通（路线 A，路线 B 的对应命令写在括号里）：

1. **认准新硬盘。** `lsblk`，找到没有分区、没有挂载点、大小对得上的那块（假设是 `/dev/sdb`）。（路线 B：`fallocate -l 2G ~/disk.img`。）
2. **分区。** `sudo fdisk /dev/sdb`，依次输入 `n`、`p`、回车、回车、回车、`p`、`w`；`lsblk /dev/sdb` 确认出现了 `sdb1`。（路线 B 跳过。）
3. **格式化。** `sudo mkfs.ext4 /dev/sdb1`，记下 `Filesystem UUID`。（路线 B：`mkfs.ext4 ~/disk.img`。）
4. **挂载。**

    ```bash
    sudo mkdir -p /data
    sudo mount /dev/sdb1 /data          # 路线 B：sudo mount -o loop ~/disk.img /data
    sudo chown $USER:$USER /data
    df -h /data
    ```

5. **写 fstab 并检查。**

    ```bash
    sudo cp /etc/fstab /etc/fstab.bak
    sudo blkid /dev/sdb1                # 复制 UUID；路线 B 不需要
    sudo vim /etc/fstab                 # 在末尾加一行，见下
    sudo systemctl daemon-reload
    sudo findmnt --verify
    sudo umount /data && sudo mount -a && df -h /data
    ```

    路线 A 加：`UUID=你的UUID  /data  ext4  defaults,nofail  0  2`；路线 B 加：`/home/你的用户名/disk.img  /data  ext4  loop,nofail  0  0`。

6. **重启验证。** `sudo reboot`（WSL 在 PowerShell 运行 `wsl --shutdown` 后重新打开），登录后 `df -h /data`。

第二档 · 改一改：

1. 在 `/data` 里建一个文件，然后 `sudo umount /data`，`ls /data` 看文件还在不在；再 `sudo mount -a`，又能看到了吗？解释原因（可以用[分区与挂载](../../sims/mount-map/index.md)动画验证）。
2. 故意把 fstab 里那行的 UUID 改错一位，运行 `sudo findmnt --verify` 和 `sudo mount -a`，记下报错，然后用备份恢复。**不要在改错的状态下重启。**

第三档 · 挑战（选做，仅路线 A）：再加一块硬盘，按 8.3 节建一个 LVM 卷组和逻辑卷挂到 `/models`，往里面放一个大文件（`fallocate -l 1G /models/test.bin`），再用 `lvextend -r` 在线扩容，比较扩容前后的 `df -h /models`。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 新硬盘的设备名和大小（路线 B 写文件名） | |
| `mkfs.ext4` 输出的 UUID | |
| 挂载后 `df -h /data` | |
| 你写进 fstab 的那一行 | |
| `findmnt --verify` 的结果 | |
| 重启后 `df -h /data` | |
| UUID 写错时的两个报错 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `lsblk` 看不到新硬盘 | 虚拟机没加上，或加盘后没重启 | 关机检查虚拟机设置；云服务器确认已“挂载”到这台实例 |
| `fdisk: cannot open /dev/sdb: Permission denied` | 没加 sudo | `sudo fdisk /dev/sdb` |
| `mount: /data: mount point does not exist.` | 没建挂载点 | `sudo mkdir -p /data` |
| `wrong fs type, bad option, bad superblock` | 没格式化，或挂成了整块盘 `/dev/sdb` 而不是分区 `/dev/sdb1` | 检查设备名，先 `mkfs` |
| 重启后 `/data` 是空的、`df` 里没有 | fstab 没写对或没保存 | `cat /etc/fstab` 检查，`sudo mount -a` 看报错 |

**思考与练习**

1. 为什么 fstab 推荐用 UUID 而不是 `/dev/sdb1`？
2. `nofail` 选项在什么情况下能“救命”？

**实验报告要求**：提交记录表，附 `lsblk` 和重启后 `df -h` 的截图。

### 实验 8-3 ☆ 找出变慢的原因 { #8-3 }

**实验目的**

1. 能按 8.6.1 节的顺序排查系统变慢的原因；
2. 会用 `uptime`、`top`、`free`、`vmstat`、`iostat` 区分 CPU、内存、磁盘三种瓶颈。

**实验环境**：Ubuntu 24.04；`sudo apt install sysstat`（提供 `iostat`）。可以先用[负载仪表盘](../../sims/load-dash/index.md)动画预习。

**实验数据**：随书源码 `labs/app/hog.sh`（捣乱脚本），复制到家目录。它只影响当前用户，10 分钟后自动停止。

**实验步骤**

第一档 · 跑通：分别指定三种问题，记录每种情况下各命令的特征。

1. `bash hog.sh cpu`，等 1 分钟，依次运行 `uptime`、`top`（看 `%Cpu(s)` 和进程列表，按 `q` 退出）、`vmstat 2 3`。然后 `bash hog.sh stop`。
2. `bash hog.sh mem`，等 20 秒，运行 `free -h`、`top -o %MEM`，记下占内存最多的进程和它的 RES。然后 `bash hog.sh stop`。
3. `bash hog.sh disk`，**马上**运行 `vmstat 1 5` 和 `iostat -x 2 2`，再看 `top` 里有没有 `D` 状态的进程。然后 `bash hog.sh stop`。

第二档 · 改一改：运行 `bash hog.sh`（不带参数），它会随机制造一种问题而不告诉你。按 8.6.1 节的排查顺序找出原因，写下判断依据，最后 `bash hog.sh answer` 核对答案，`bash hog.sh stop` 停止。重复 2～3 次。

第三档 · 挑战（选做）：在 `hog.sh cpu` 运行时，同时在另一个终端用 `time python3 -c "sum(range(10**8))"` 测一段计算要多久，和不运行 hog 时比较；如果你的电脑是 4 核以上，试着把 hog.sh 里的 `for i in 1 2` 改成 `1 2 3 4 5 6 7 8`，再看负载和耗时。

**运行结果（参考）**

```text
xiaoxu@xinghuo:~$ bash hog.sh cpu
已开始制造问题：cpu（600 秒后自动停止，提前停止用 bash hog.sh stop）
xiaoxu@xinghuo:~$ vmstat 2 3
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
 2  0      0 2422396  70948 316332    0    0   602   146 1694    1 21  9 69  0  0  0
 2  0      0 2422396  70948 316356    0    0     0     0 2171   26 49  1 50  0  0  0
 2  0      0 2422396  70948 316356    0    0     0     0 2133   30 49  1 50  0  0  0
xiaoxu@xinghuo:~$ bash hog.sh
系统开始变慢了……请用本章学的命令找出原因（600 秒后自动停止）。
查完后运行 bash hog.sh answer 看答案，bash hog.sh stop 停止。
```

CPU 问题的特征：`r` 为 2（两个进程在用 CPU），`us` 约 50%（4 核里占满了 2 个），`wa`、`si`、`so` 都是 0。

**实验记录表**

| 问题类型 | `uptime` 负载 | `top` 的 us / wa | `free` 的 available | `vmstat` 的 r / b / bo | 罪魁祸首进程 |
|---|---|---|---|---|---|
| cpu | | | | | |
| mem | | | | | |
| disk | | | | | |
| 随机（你的判断） | | | | | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `iostat: command not found` | 没装 sysstat | `sudo apt install sysstat` |
| disk 模式看不到明显的写入 | 你的硬盘很快，2 GB 几秒就写完了 | 启动后立刻运行 `vmstat 1 5`；或把脚本里 `count=2048` 改大（注意剩余空间） |
| mem 模式 `free` 变化不大 | 电脑内存很大，1.5 GB 不明显 | 看 `top -o %MEM` 第一名的 RES 即可 |
| 实验后系统还是慢 | 捣乱进程没停 | `bash hog.sh stop`；`pgrep -a sha256sum` 确认 |

**思考与练习**

1. disk 模式下 CPU 并不忙，为什么 load average 也会升高？
2. 如果 `free` 显示 free 只有 200 MB，但 available 有 5 GB，内存够不够用？为什么？

**实验报告要求**：提交记录表，附随机模式下你用来判断的命令截图。

## 本章小结

- 硬盘是 `/dev` 下的文件（sda、sdb、nvme0n1），可以划分成**分区**（sdb1）；分区要**格式化**（建立**文件系统**，ext4、xfs）后**挂载**到目录树上才能用。`lsblk`、`lsblk -f`、`df -h` 查看。
- 加一块数据盘：`lsblk` 认准 → `fdisk` 分区（n、p、回车、w）→ `mkfs.ext4` → `mkdir` 挂载点 → `mount` → 写 **fstab**（UUID、挂载点、类型、`defaults,nofail`、0、2）→ `findmnt --verify`、`mount -a` 检查后再重启。WSL 用文件模拟磁盘：`mount -o loop`。
- **LVM** 三层：物理卷 PV（`pvcreate`）→ 卷组 VG（`vgcreate`、`vgextend`）→ 逻辑卷 LV（`lvcreate`、`lvextend -r`），能在线扩容。
- 找空间：`df -h` 看哪个分区满，`du -sh`、`du -h --max-depth=1 | sort -h` 找大目录，`find -size +100M`、`-mtime +30` 找大文件、旧文件；清日志用 `>`，“删了不释放”用 `lsof +L1` 查。
- 监控：**load average** 和核心数比；`top` 看 us、wa 和占 CPU 的进程；`free -h` 看 **available**；`vmstat` 看 r、b、si/so、bo；`iostat -x` 看 %util。数据来自 `/proc`。
- 排查顺序：uptime → top → free → vmstat/iostat → df。优化：关不用的服务、加 **swap**（swapfile）、**日志轮转**（logrotate）。
- `nvidia-smi` 看 GPU 型号、显存、利用率和占用进程。

```mermaid
mindmap
  root((第 8 章<br/>磁盘与监控))
    磁盘
      sda sdb nvme0n1
      分区 sdb1
      lsblk df -h
    文件系统
      ext4 xfs
      mkfs 格式化
    挂载
      mount umount
      fstab UUID nofail
      findmnt --verify
    LVM
      PV VG LV
      lvextend -r
      vgextend 加盘
    找空间
      du -sh
      find -size -mtime
      lsof +L1
    监控
      load average
      top us wa
      free available
      vmstat iostat
      proc
    调优
      排查顺序
      swap
      logrotate
    GPU
      nvidia-smi
```

**下一章预告**

服务器的硬盘和性能都有了保障，接下来要让它“连上外面的世界”。学校要给服务器分配固定 IP，小许希望在宿舍也能安全地登录服务器、传文件，用户的浏览器要能通过 Nginx 访问到情感分析应用，而不该开放的端口要用防火墙挡住。下一章学习**网络配置与远程管理**：`ip`、`ping`、`ss`，netplan 配置固定 IP，SSH 密钥登录和 `scp` 传文件，Nginx 反向代理，以及 ufw 防火墙。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref8-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref8-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第 15 章“存储介质”讲 mount、fdisk、mkfs 和 fstab，与 8.1、8.2 节对应。</span>
- <span id="ref8-2"></span>[2] 鸟哥. 鸟哥的 Linux 私房菜：基础学习篇[M]. 4 版. 北京: 人民邮电出版社, 2018.
    <span class="ref-note">第 7 章讲磁盘与文件系统管理，第 14 章讲 LVM，内容更深入。</span>
- <span id="ref8-3"></span>[3] GREGG B. Systems Performance: Enterprise and the Cloud[M]. 2nd ed. Boston: Addison-Wesley, 2020.
    <span class="ref-note">系统性能分析的经典著作，8.6.1 节的排查顺序借鉴了书中“USE 方法”（使用率、饱和度、错误）的思路，适合有兴趣深入的同学。</span>

**官方文档**

- <span id="ref8-4"></span>[4] Ubuntu Manpage Repository. fstab(5)[EB/OL]. [2026-11-01]. <https://manpages.ubuntu.com/manpages/noble/man5/fstab.5.html>.
    <span class="ref-note">fstab 六个字段和 `nofail` 等选项的权威说明，对应 8.2.4 节。</span>
- <span id="ref8-5"></span>[5] Red Hat. Configuring and managing logical volumes[EB/OL]. [2026-11-01]. <https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/configuring_and_managing_logical_volumes/>.
    <span class="ref-note">LVM 的完整说明，命令在 Ubuntu 和 openEuler 上通用，对应 8.3 节。</span>
- <span id="ref8-6"></span>[6] KERRISK M. proc(5) — Linux manual page[EB/OL]. [2026-11-01]. <https://man7.org/linux/man-pages/man5/proc.5.html>.
    <span class="ref-note">`/proc/loadavg`、`/proc/meminfo` 等文件各字段的含义，对应 8.5.5 节。</span>
- <span id="ref8-7"></span>[7] NVIDIA. NVIDIA System Management Interface (nvidia-smi)[EB/OL]. [2026-11-01]. <https://docs.nvidia.com/deploy/nvidia-smi/index.html>.
    <span class="ref-note">nvidia-smi 输出各字段的官方说明，对应 8.8 节。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="B" markdown>

**1.** `/dev/sdb2` 表示（　　）。

- A. 第 2 块硬盘的第 1 个分区
- B. 第 2 块硬盘的第 2 个分区
- C. 第 1 块硬盘的第 2 个分区
- D. 第 2 块 NVMe 固态硬盘

</div>

??? tip "答案与解析"
    **答案：B**

    sda、sdb 分别是第 1、2 块硬盘，后面的数字是分区编号。

    考查：设备命名 · 认知层次：记忆 · [回看 8.1.1](#811)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**2.** 查看各分区使用率（已用、可用、Use%）的命令是（　　）。

- A. `du -sh`
- B. `lsblk`
- C. `df -h`
- D. `free -h`

</div>

??? tip "答案与解析"
    **答案：C**

    `df -h` 列出已挂载文件系统的大小和使用率；`du` 统计目录或文件占用的空间；`lsblk` 列出硬盘和分区的结构；`free` 看内存。

    考查：df 与 du · 认知层次：记忆 · [回看 8.1.3](#813)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**3.** 给新硬盘的分区 `/dev/sdb1` 建立 ext4 文件系统的命令是（　　）。

- A. `sudo mkfs.ext4 /dev/sdb1`
- B. `sudo fdisk /dev/sdb1`
- C. `sudo mount /dev/sdb1`
- D. `sudo format /dev/sdb1`

</div>

??? tip "答案与解析"
    **答案：A**

    `mkfs.ext4` 格式化；`fdisk` 用来分区，参数是整块硬盘；Linux 没有 `format` 命令。

    考查：格式化 · 认知层次：应用 · [回看 8.2.2](#822)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**4.** `/etc/fstab` 中某行为 `UUID=c6f9…  /data  ext4  defaults,nofail  0  2`，其中 `/data` 表示（　　）。

- A. 设备名
- B. 文件系统类型
- C. 挂载选项
- D. 挂载点

</div>

??? tip "答案与解析"
    **答案：D**

    六个字段依次是：设备、挂载点、类型、选项、dump、检查顺序。

    考查：fstab 字段 · 认知层次：理解 · [回看 8.2.4](#824)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**5.** 在 LVM 中，把多个物理卷合在一起形成的“存储池”叫（　　）。

- A. 逻辑卷（LV）
- B. 卷组（VG）
- C. 分区
- D. 挂载点

</div>

??? tip "答案与解析"
    **答案：B**

    物理卷（PV）→ 卷组（VG）→ 逻辑卷（LV）。卷组是池子，逻辑卷是从池子里划出来当分区用的。

    考查：LVM 三层 · 认知层次：理解 · [回看 8.3.1](#831)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**6.** 要把逻辑卷 `/dev/vg_ai/lv_models` 增加 3 GB，并同时扩大其上的文件系统，应使用（　　）。

- A. `sudo lvcreate -L +3G /dev/vg_ai/lv_models`
- B. `sudo vgextend -L +3G vg_ai`
- C. `sudo lvextend -r -L +3G /dev/vg_ai/lv_models`
- D. `sudo resize2fs -L +3G /dev/vg_ai/lv_models`

</div>

??? tip "答案与解析"
    **答案：C**

    `lvextend` 扩大逻辑卷，`-r` 同时扩大文件系统；`vgextend` 是把新的物理卷加进卷组。

    考查：LVM 扩容 · 认知层次：应用 · [回看 8.3.3](#833)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**7.** 一台 4 核 CPU 的服务器，`uptime` 显示 `load average: 9.85, 8.70, 6.12`，说明（　　）。

- A. 负载远超核心数，有大量任务在排队，且负载还在上升
- B. 系统很空闲
- C. 负载正在下降
- D. CPU 使用率是 9.85%

</div>

??? tip "答案与解析"
    **答案：A**

    负载 9.85 是核心数 4 的两倍多，说明有进程在排队；1 分钟的值大于 15 分钟的值，说明在上升。load average 不是百分比。

    考查：load average · 认知层次：分析 · [回看 8.5.1](#851)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**8.** 判断内存是否真的不够用，`free -h` 中最该看的一列是（　　）。

- A. total
- B. free
- C. buff/cache
- D. available

</div>

??? tip "答案与解析"
    **答案：D**

    Linux 会把空闲内存拿去做缓存，所以 free 小是正常的；available 才是程序还能用的内存。

    考查：free 与 available · 认知层次：理解 · [回看 8.5.3](#853)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**9.** `top` 中 `%Cpu(s)` 一行的 `wa` 很高，而 `us` 很低，说明系统的瓶颈最可能在（　　）。

- A. CPU 计算
- B. 硬盘读写
- C. 网络
- D. 显卡

</div>

??? tip "答案与解析"
    **答案：B**

    wa 是 CPU 在等硬盘读写的时间比例。CPU 闲着、大家在等硬盘，下一步用 `iostat -x` 看是哪块盘。

    考查：CPU 指标 · 认知层次：分析 · [回看 8.5.2](#852)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**10.** 给服务器新加一块数据盘并开机自动挂载，需要的步骤有（　　）。

- A. 用 `fdisk` 分区，`mkfs.ext4` 格式化
- B. 重新安装操作系统
- C. 建挂载点目录并用 `mount` 挂载
- D. 在 `/etc/fstab` 中添加一行

</div>

??? tip "答案与解析"
    **答案：ACD**

    加数据盘不需要重装系统。完整步骤：分区 → 格式化 → 建挂载点 → 挂载 → 写 fstab 并检查。

    考查：加数据盘 · 认知层次：应用 · [回看 8.2](#82)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**11.** 关于修改 `/etc/fstab`，下列做法正确的有（　　）。

- A. 修改前先备份
- B. 数据盘加 `nofail` 选项
- C. 改完立刻重启，看能不能开机
- D. 改完用 `sudo findmnt --verify` 和 `sudo mount -a` 检查

</div>

??? tip "答案与解析"
    **答案：ABD**

    不检查就重启，万一写错可能进入紧急模式。应先用 `findmnt --verify`、`mount -a` 检查无误再重启。

    考查：fstab 安全 · 认知层次：评价 · [回看 8.2.4](#824)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BC" markdown>

**12.** 删除了一个 2 GB 的日志文件，`df -h` 显示的可用空间却没有增加，可能的原因和处理方法有（　　）。

- A. 硬盘坏了，要更换硬盘
- B. 这个文件仍被某个进程打开，空间要等进程关闭文件后才释放
- C. 用 `sudo lsof +L1` 找到这个进程，重启它
- D. 再运行一次 `rm`

</div>

??? tip "答案与解析"
    **答案：BC**

    `rm` 只删除了文件名，打开它的进程还在用。以后清空日志用 `> 文件名`。

    考查：删了不释放 · 认知层次：分析 · [回看 8.4.3](#843)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ABC" markdown>

**13.** 下列关于 swap 的说法，正确的有（　　）。

- A. swap 是内存不够时借用的硬盘空间
- B. 大量使用 swap 时系统会明显变慢
- C. 可以用一个文件做 swap，并写进 fstab 开机启用
- D. 有了 swap 就不需要内存了

</div>

??? tip "答案与解析"
    **答案：ABC**

    硬盘比内存慢得多，swap 只是救急，不能代替内存。

    考查：swap · 认知层次：理解 · [回看 8.6.2](#862)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** 卸载分区的命令是 `unmount`。

</div>

??? tip "答案与解析"
    **答案：×**

    是 `umount`，没有字母 n。

    考查：umount · 认知层次：记忆 · [回看 8.2.3](#823)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** 在 fstab 中推荐用 UUID 而不是 `/dev/sdb1` 指定设备，因为增减硬盘后设备名可能改变，UUID 不会。

</div>

??? tip "答案与解析"
    **答案：√**

    UUID 是格式化时生成的文件系统编号，用 `blkid` 查看。

    考查：fstab 与 UUID · 认知层次：理解 · [回看 8.2.4](#824)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**16.** 用 LVM 管理的逻辑卷可以在不卸载、不停服务的情况下扩大容量。

</div>

??? tip "答案与解析"
    **答案：√**

    `lvextend -r` 支持在线扩容，ext4 和 xfs 都支持在线扩大。

    考查：LVM 在线扩容 · 认知层次：理解 · [回看 8.3.3](#833)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**17.** `free -h` 中 free 一列很小，说明服务器内存不够用了，必须马上加内存。

</div>

??? tip "答案与解析"
    **答案：×**

    Linux 会把空闲内存用作缓存，free 小是正常的；要看 available 和 swap 的使用情况。

    考查：free 与 available · 认知层次：分析 · [回看 8.5.3](#853)
    { .quiz-meta }

**四、简答题**

**18.** 星火服务器报 `No space left on device`。请写出排查和处理的步骤（每一步写出命令）。

??? tip "答案与解析"
    **参考答案：** ① `df -h` 看哪个分区 Use% 接近 100%（如 `/`）；如果空间还有，用 `df -i` 看是不是 inode 用完了。② 对满的分区，用 `sudo du -h --max-depth=1 / 2>/dev/null | sort -h` 逐层往下找大目录，如 `/home/xiaoxu/xinghuo`。③ 用 `find 目录 -type f -size +100M -exec ls -lh {} \;` 找大文件，用 `-mtime +30` 找旧文件。④ 和组里确认后清理：旧检查点 `find ... -delete`，正在写的日志用 `> 文件` 清空，系统日志 `sudo journalctl --vacuum-size=100M`，`sudo apt clean`。⑤ 删除后空间没释放，用 `sudo lsof +L1` 找到占着文件的进程并重启它。⑥ 长期方案：配置 logrotate；数据和模型放到单独的数据盘或 LVM 逻辑卷上，不够了在线扩容。

    考查：空间排查 · 认知层次：应用 · [回看 8.4](#84)
    { .quiz-meta }

**19.** 用户反映服务器很卡。`uptime` 显示 4 核 CPU 的负载为 6.2，`top` 中 `us` 只有 3%，`wa` 为 45%，`vmstat` 中 `b` 列长期为 4。分析原因，并说明下一步该怎么做。

??? tip "答案与解析"
    **参考答案：** 负载 6.2 超过核心数 4，但 us 很低，说明负载不是 CPU 计算造成的；wa 高达 45%，`b` 列有 4 个进程在等硬盘（D 状态，它们也计入负载），所以瓶颈在**硬盘读写**。下一步：用 `iostat -x 2` 看哪块硬盘的 %util 接近 100%、读还是写多；在 `top` 中找状态为 D 的进程，或用 `sudo iotop`（需安装）看是哪个进程在大量读写；确认是否有异常程序（如疯狂写日志），停掉它或调整它的日志级别，必要时把数据放到更快的硬盘上。

    考查：性能排查 · 认知层次：分析 · [回看 8.6.1](#861)
    { .quiz-meta }

**五、实操题**

**20.** 在自己的 Ubuntu 中完成并写出命令：① 用文件模拟一块 1 GB 的硬盘并格式化为 ext4；② 挂载到 `/mnt/test`，并把挂载点交给自己；③ 在里面建一个文件，用 `df -h` 确认它在哪个设备上；④ 卸载后再挂载，确认文件还在；⑤ 查看当前系统的负载、内存可用量和根分区使用率。

??? tip "答案与解析"
    **参考做法：** ① `fallocate -l 1G ~/test.img`，`mkfs.ext4 ~/test.img`；② `sudo mkdir -p /mnt/test`，`sudo mount -o loop ~/test.img /mnt/test`，`sudo chown $USER:$USER /mnt/test`；③ `echo hello > /mnt/test/a.txt`，`df -h /mnt/test/a.txt`，显示 `/dev/loop0`（编号可能不同）；④ `sudo umount /mnt/test`，`ls /mnt/test`（空），`sudo mount -o loop ~/test.img /mnt/test`，`cat /mnt/test/a.txt` 输出 hello；⑤ `uptime`（或 `cat /proc/loadavg`），`free -h` 看 available，`df -h /` 看 Use%。做完后 `sudo umount /mnt/test`，`rm ~/test.img`。

    考查：挂载与监控综合 · 认知层次：应用 · [回看 8.2](#82)
    { .quiz-meta }
