---
title: 附录 C 常见报错速查
description: 按类别汇总全书各章的常见报错、原因和解决办法，每条都能回到正文对应小节
---

# 附录 C 常见报错速查

遇到报错不要慌，按下面三步走，大部分问题自己就能解决：

1. **看最后一行英文**：报错信息通常会说清是哪个命令、哪个文件、什么问题。复制最关键的那几个词（如 `Permission denied`、`No such file or directory`）。
2. **按关键词查下表**：先在“关键词索引”里找到大类，再到对应小节找具体的现象。网页版可以按 ++ctrl+f++ 直接搜索关键词。
3. **查日志**：服务类问题看 `systemctl status 服务名` 和 `journalctl -u 服务名`，Nginx 看 `/var/log/nginx/` 下的错误日志，登录问题看 `/var/log/auth.log`（第 7、9 章）。

!!! tip "求助时附上这三样"
    问老师、同学或 AI 时，附上：① 你输入的完整命令；② 完整的报错信息（复制文字，不要只说“报错了”）；③ 你已经试过什么。这样别人才能快速帮到你。

## 关键词索引 { #c-index }

| 报错里的关键词 | 大多是什么问题 | 先看哪里 |
|---|---|---|
| `command not found` | 命令拼错、软件没装、不在 PATH 中；脚本里也可能是等号两边有空格 | [C.2](#c-2)、[C.10](#c-10) |
| `No such file or directory` | 路径写错，或者文件真的不存在 | [C.2](#c-2)、[C.3](#c-3) |
| `Permission denied` | 权限不够：没加 sudo、没有 x 权限、不是属主 | [C.5](#c-5) |
| `not in the sudoers file` | 用户不在 sudo 组 | [C.5](#c-5) |
| `Unable to locate package`、`Could not get lock` | 包名错或没 update、另一个 apt 在运行 | [C.6](#c-6) |
| `externally-managed-environment`、`ModuleNotFoundError` | 没有在虚拟环境里装 Python 库 | [C.6](#c-6) |
| `status=203/EXEC`、`daemon-reload`、`not found`（服务） | 服务的程序路径不对、改了配置没重载、服务名写错 | [C.7](#c-7) |
| `No space left on device` | 磁盘满了，或 inode 用完了 | [C.8](#c-8) |
| `target is busy`、`wrong fs type`、`emergency mode` | 挂载问题 | [C.8](#c-8) |
| `Couldn't connect to server`（马上报错） | 能到达主机，但端口没有程序监听 | [C.9](#c-9) |
| `Connection timed out`（等很久才报错） | 被防火墙丢弃，或地址写错 | [C.9](#c-9) |
| `Name or service not known` | 域名解析不出来 | [C.9](#c-9) |
| `Permission denied (publickey)` | SSH 密钥没配好 | [C.9](#c-9) |
| `502 Bad Gateway` | Nginx 后面的应用没运行 | [C.9](#c-9) |
| `syntax error`、`unexpected end of file`、`$'\r'` | 脚本语法错误或 Windows 换行符 | [C.10](#c-10) |
| `E37`、`E212`、`swap file` | vim 的保存和权限问题 | [C.4](#c-4) |

## C.1 安装与环境（第 1 章） { #c-1 }

详细说明见第 1 章[1.7 节](../chapters/01-intro/index.md#17)。

| 现象或报错 | 原因 | 解决 |
|---|---|---|
| PowerShell 里运行 `wsl --install` 提示“请求的操作需要提升” | 没有用管理员身份打开 PowerShell | 在开始菜单里右击 PowerShell，选“以管理员身份运行” |
| 运行 `wsl --install` 只显示一大段帮助文字 | 电脑上已经装过 WSL 的部分组件 | 改用 `wsl --install -d Ubuntu-24.04`；仍不行就运行 `wsl --update` 后再试 |
| 安装时提示需要启用虚拟化 | BIOS 里的虚拟化（Intel VT-x / AMD-V）没有开 | 重启进 BIOS 开启虚拟化；不会操作就改走虚拟机路线或请老师帮忙 |
| 下载卡在 0.0% 不动 | 网络连接微软服务器慢 | 改用 `wsl --install --web-download -d Ubuntu-24.04`，或换个时间、换个网络 |
| 设置密码时屏幕上什么都不显示 | 这是 Linux 的安全设计，输入密码时不显示任何字符 | 照常输入，输完按回车 |
| `Command 'whoaim' not found, did you mean: ...` | 命令拼错了，系统猜你想输入 `whoami` | 核对拼写，Linux 区分大小写，`Whoami` 也不行 |
| 提示符最后是 `#` 而不是 `$` | 当前是 root 管理员 | 小心操作；学习时用普通用户（第 5 章） |

## C.2 命令行（第 2 章） { #c-2 }

详细说明见第 2 章[2.9 节](../chapters/02-command-line/index.md#29)。

| 现象或报错 | 原因 | 解决 |
|---|---|---|
| `xxx: command not found` | 命令名拼错，或软件没装，或程序所在目录不在 PATH 里 | 检查拼写（用 Tab 补全）；用 `which` 查；用完整路径运行或把目录加入 PATH |
| `No such file or directory` | 路径写错，或文件真的不存在 | 用 `pwd` 确认自己在哪；用 `ls` 看看目标在不在；用 Tab 补全路径 |
| `invalid option` | 选项写错或大小写错 | 运行 `命令 --help` 查正确写法 |
| 在 man 手册里出不来 | 不知道退出键 | 按 `q` |
| 命令行出现 `>`，怎么输入都不执行 | 有一个引号没有配对，bash 在等你输完 | 按 ++ctrl+c++ 放弃这一行，重新输入 |
| `ls` 看不到 `.bashrc` | 它是隐藏文件 | 用 `ls -a` |
| `cd` 进不去带空格的目录，如 `my dir` | 空格被当成了分隔符 | 用引号 `cd "my dir"`，或用 Tab 补全（会自动写成 `my\ dir`） |
| 定义的别名、改的 PATH 第二天没了 | 只对当前终端有效 | 写进 `~/.bashrc`，再 `source ~/.bashrc` |

## C.3 文件与目录（第 3 章） { #c-3 }

详细说明见第 3 章[3.9 节](../chapters/03-files/index.md#39)。

| 现象或报错 | 原因 | 解决 |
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

## C.4 vim 与文本处理（第 4 章） { #c-4 }

详细说明见第 4 章[4.7 节](../chapters/04-text/index.md#47)。

| 现象或报错 | 原因 | 解决 |
|---|---|---|
| 在 vim 里按键没反应或乱跳，打不了字 | 在普通模式，按键被当成命令 | 按 `i` 进入插入模式 |
| `E37: No write since last change` | 文件改了没保存就 `:q` | `:wq` 保存退出，或 `:q!` 放弃修改 |
| 输入 `:wq` 却变成了文字 | 还在插入模式 | 先按 ++esc++ |
| 打开文件时提示 `Found a swap file` | 上次 vim 没有正常退出，留下了 `.swp` 交换文件 | 按 `R` 恢复或 `E` 直接编辑；确认无用后删除 `.文件名.swp` |
| `E212: Can't open file for writing` | 没有权限修改这个文件（如 `/etc` 下的文件） | `:q!` 退出，用 `sudo vim 文件` 重新打开（第 5 章） |
| 用 `>` 后文件里只剩一行 | `>` 会覆盖原内容 | 追加用 `>>`；用备份恢复 |
| `uniq -c` 计数不对，同一个 IP 出现好几次 | 没有先 `sort`，重复行不相邻 | 在 `uniq` 前加 `sort` |
| `sort` 后 10 排在 2 前面 | 按字符排序 | 加 `-n` |
| `cut` 取出的列是空的 | 分隔符不对，或有连续的空格 | 检查 `-d`；先用 `tr -s " "` 压缩空格，或改用 `awk` |
| `awk` 输出整行或空行 | 程序用了双引号，`$1` 被 bash 替换掉了 | 用单引号 `'{print $1}'` |

## C.5 用户与权限（第 5 章） { #c-5 }

详细说明见第 5 章[5.9 节](../chapters/05-users/index.md#59)。

| 现象或报错 | 原因 | 解决 |
|---|---|---|
| `Permission denied` | 当前身份对应的那一组缺少需要的权限 | `ls -l` 看权限和属主属组，`id` 看自己的身份，对照[第 5 章 5.4.3 节](../chapters/05-users/index.md#543)判断；只补需要的权限 |
| `./deploy.sh: Permission denied` | 脚本没有 x 权限 | `chmod u+x deploy.sh`，或用 `bash deploy.sh` 运行 |
| `xxx is not in the sudoers file.` | 用户不在 sudo 组 | 由管理员 `sudo usermod -aG sudo xxx`，对方重新登录 |
| 加了组还是没权限 | 组成员关系在登录时读取，当前终端还是旧身份 | 退出重新登录，用 `id` 确认 |
| 新用户登录后没有家目录、没有 Tab 补全 | `useradd` 没加 `-m`、`-s /bin/bash` | `sudo mkhomedir_helper 用户`，`sudo usermod -s /bin/bash 用户` |
| `useradd: user 'xiaoli' already exists` | 用户已存在 | 换个名字，或用 `usermod` 修改 |
| `chmod: changing permissions of 'x': Operation not permitted` | 不是文件属主 | 用 `sudo`，或请属主修改 |
| 用 sudo 建的文件自己改不了 | 文件属于 root | `sudo chown 自己:自己 文件`；以后不需要时别用 sudo |
| 能看到目录里的文件名，但打不开文件 | 目录有 r 没有 x | 给目录加 x |
| 自己的文件却删不掉 | 删除看的是所在目录的 w 权限（或目录有粘滞位） | 检查目录权限 |

## C.6 软件安装（第 6 章） { #c-6 }

详细说明见第 6 章[6.9 节](../chapters/06-packages/index.md#69)。

| 现象或报错 | 原因 | 解决 |
|---|---|---|
| `E: Unable to locate package xxx` | 包名写错；或者从没运行过 `apt update`，索引里还没有这个包 | 先 `sudo apt update`，再用 `apt search` 查准确的包名 |
| `E: Could not open lock file /var/lib/dpkg/lock-frontend - open (13: Permission denied)`，下一行 `are you root?` | 安装没加 `sudo` | 前面加 `sudo` |
| `Waiting for cache lock: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process …` | 另一个 apt 正在运行（可能是系统在后台自动更新） | 等几分钟再试，不要删锁文件；第 7 章学习查看是哪个进程 |
| `W: Failed to fetch ... Could not resolve` | 网络不通或镜像地址写错 | 检查网络和地址拼写，必要时用备份恢复 |
| `E: Malformed entry ... in sources file` | 软件源文件格式写坏了 | 用备份恢复 `ubuntu.sources` |
| 下载很慢或卡住 | 官方源在国外 | 换国内镜像（[第 6 章 6.2.2 节](../chapters/06-packages/index.md#622)） |
| `python: command not found` | Ubuntu 只有 `python3` | 用 `python3`；或在虚拟环境里用 `python` |
| `error: externally-managed-environment` | 在系统 Python 上用 pip | 建虚拟环境并激活后再装 |
| `ensurepip is not available` | 没装 `python3-venv` | `sudo apt install python3-venv`，删掉建了一半的目录重建 |
| 刚装好的库 `import` 时报 `ModuleNotFoundError` | 装库和运行程序不在同一个环境（比如忘了激活） | 激活虚拟环境，用 `which python` 确认 |
| `curl: (7) Failed to connect to localhost port 80 after 0 ms: Couldn't connect to server` | Nginx 没在运行 | `sudo systemctl start nginx`，再看 `systemctl status nginx` |

## C.7 进程、服务与定时任务（第 7 章） { #c-7 }

详细说明见第 7 章[7.8 节](../chapters/07-processes/index.md#78)。

| 现象或报错 | 原因 | 解决 |
|---|---|---|
| 关掉终端后程序没了 | 前台或普通后台作业随终端结束（SIGHUP） | 临时任务用 `nohup ... &` 或 tmux；长期运行的做成服务 |
| `kill: (1234) - Operation not permitted` | 不是自己的进程 | 确认 PID 无误后 `sudo kill` |
| `kill` 之后进程还在 | 程序在处理 SIGTERM，或者卡住了 | 等几秒；还在就 `kill -9` |
| `jobs` 看不到刚才的后台任务 | 换了终端，作业只属于启动它的终端 | 用 `pgrep -a 名字` 或 `ps aux` 找 |
| `systemctl status` 显示 `status=203/EXEC` | `ExecStart` 的程序路径不对或没有执行权限 | 检查路径是否是绝对路径、文件是否存在 |
| 改了 `.service` 没生效，提示 `Run 'systemctl daemon-reload'` | 没有重新加载单元文件 | `sudo systemctl daemon-reload` 后再 `restart` |
| 服务重启后没有自动起来 | 只 `start` 了，没有 `enable` | `sudo systemctl enable 服务名` |
| `Failed to start xinghu.service: Unit xinghu.service not found.` | 服务名写错，或单元文件没放到 `/etc/systemd/system/` | 检查文件名和位置 |
| 终端能跑的命令，放进 cron 就失败 | cron 的工作目录和 PATH 不同 | 全部写绝对路径，输出重定向到日志文件看报错 |
| cron 任务一点反应都没有 | 时间字段写错，或命令里有没转义的 `%` | 用 [crontab 翻译器](../sims/cron-translator/index.md)检查；`%` 写成 `\%`；`sudo journalctl -u cron` 看是否执行了 |
| `System has not been booted with systemd` | WSL 没有启用 systemd | 按[第 7 章 7.7 节](../chapters/07-processes/index.md#77)的说明启用 |

## C.8 磁盘与系统监控（第 8 章） { #c-8 }

详细说明见第 8 章[8.7 节](../chapters/08-storage/index.md#87)。

| 现象或报错 | 原因 | 解决 |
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

## C.9 网络与远程登录（第 9 章） { #c-9 }

详细说明见第 9 章[9.10 节](../chapters/09-network/index.md#910)。

| 现象或报错 | 原因 | 解决 |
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

## C.10 Shell 脚本（第 10 章） { #c-10 }

详细说明见第 10 章[10.9 节](../chapters/10-shell-script/index.md#109)、[10.6.4 节](../chapters/10-shell-script/index.md#1064)。

| 现象或报错 | 原因 | 解决 |
|---|---|---|
| `line 1: a: command not found`（`a` 是你的变量名） | 赋值时等号两边有空格：`a = 5` | `a=5` |
| `` [: missing `]' `` 或 `[5: command not found` | 方括号里侧没有空格 | `[ 5 -gt 3 ]` |
| `[: =: unary operator expected` | 变量为空又没加引号 | `[ "$a" = abc ]` |
| `` syntax error near unexpected token `fi' `` | `if` 后少了 `then`（`for`、`while` 少了 `do` 时，报错的是 `do` 后面那一行的命令，如 `` `echo' ``） | 补上 `then`、`do`，写在同一行时前面加分号 |
| `line 3: syntax error: unexpected end of file` | 少了 `fi`、`done`、`esac` 或右大括号 | 检查每个 `if`、`for`、`case`、函数是否都有结尾 |
| `$'\r': command not found`、`cannot execute: required file not found` | 脚本是 Windows 格式（CRLF） | `sed -i 's/\r$//' 脚本` 或 `dos2unix` |
| `Permission denied`（运行 `./脚本` 时） | 没有执行权限 | `chmod +x 脚本`，或用 `bash 脚本` 运行 |
| 变量的值是空的 | 变量名拼错了，或名字后面紧跟字母没加 `{ }` | `bash -x` 看实际的值；写成 `${name}_old` |
| 数字比较结果不对 | 用了 `>`、`<`（成了重定向，还会多出一个文件） | 用 `-gt`、`-lt` |
| 脚本在命令行能跑，在 cron 里不行 | cron 的环境变量很少（第 7 章），相对路径的起点不同 | 脚本里用绝对路径，输出重定向到日志文件看报错 |
| 脚本运行到一半卡住不动 | 在等 `read` 的输入，或 `sudo` 在等密码，或 `while` 成了死循环 | 看看光标处有没有提示；死循环按 `Ctrl+C`，检查循环变量有没有改变 |
| `source` 运行后，当前终端被关掉了 | 脚本里有 `exit`，`source` 在当前 Shell 执行，`exit` 退出的就是当前 Shell | 这类脚本用 `bash 脚本` 运行 |
| 用 `bash 脚本` 设置的变量、`cd` 的目录，回到命令行就没了 | 脚本在子进程里运行，不影响当前 Shell | 需要保留时用 `source`；一般不需要 |
| 部署脚本报 `Permission denied`，或提示“请用 sudo 运行” | 要改系统配置，需要 root 权限 | `sudo bash 脚本`；脚本里用 `[ "$(id -u)" -ne 0 ]` 检查 |
| `sudo bash 脚本` 后，文件的主人变成了 root | 脚本以 root 身份创建了文件 | 用 `chown` 改回，或用 `sudo -u 用户 命令` 以普通用户身份执行（[10.11 节](../chapters/10-shell-script/index.md#10-11)） |
| cron 里的脚本没执行，或执行结果不对 | 没有执行权限，路径是相对的，或 cron 里 `PATH` 很短 | `chmod +x`；脚本里全部用绝对路径；把输出重定向到日志文件查看报错 |
| `for f in *.csv` 在没有 csv 文件时，`$f` 的值是 `*.csv` | 通配符匹配不到时保持原样 | 循环里先用 `[ -e "$f" ]` 判断，不存在就 `continue` |
| 第二次运行部署脚本报“已存在”而中止 | 脚本没考虑重复运行 | 做每一步之前先判断（`id 用户`、`getent group 组`、`[ -d 目录 ]`），已经做过就跳过 |

