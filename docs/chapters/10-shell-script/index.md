---
title: 第 10 章 Shell 脚本编程与综合项目
description: 编写和运行 Shell 脚本，使用变量、引号、位置参数和退出状态，用 if、case 做判断，用 for、while 做循环，用函数和 set -e 组织脚本、处理错误，用 bash -x 和 shellcheck 调试；写一个系统巡检脚本并定时运行；审查 AI 生成的脚本；最后用一键部署脚本在全新的 Ubuntu 上完成星火 AI 应用上线
---

# 第 10 章 Shell 脚本编程与综合项目

!!! abstract "本章学时"
    理论 5 学时（线上 4 + 线下 1）· 实验 1 学时（本章共 3 个实验，★ 必做 2 个；实验 10-2 是全书的综合项目）

## 学习目标

学完本章，你应该能够：

1. **会**编写、运行 Shell 脚本，**说出** `bash 脚本`、`./脚本`、`source 脚本` 三种运行方式的区别（应用、理解）；
2. **会用**变量、单双引号、`$( )`、`read`、位置参数（`$1`、`$#`、`$@`）和退出状态（`$?`）（应用）；
3. **会用** `[ ]` 做文件、数字、字符串测试，**会写** `if`、`case` 判断和 `for`、`while` 循环（应用）；
4. **会**定义和调用函数，**会用** `set -e`、`||` 处理错误，**会用** `bash -x`、`shellcheck` 找出脚本的问题（应用、分析）；
5. **读懂**别人写的脚本，能**写出**一段脚本的运行结果（分析）；
6. **会**审查 AI 生成的脚本，找出其中的风险并改写（评价）；
7. **完成**综合项目：用脚本在全新的服务器上一键部署星火 AI 应用，并写出上线文档（创造）。

!!! info "先修要求"
    第 2～9 章的全部内容。本章的脚本会把前面学过的命令串起来：`grep`、`awk`、管道和重定向（第 4 章），用户和权限（第 5 章），`apt` 和虚拟环境（第 6 章），`systemctl` 和 `cron`（第 7 章），`df`、`free`（第 8 章），Nginx 和 ufw（第 9 章）。不需要其他编程基础。

??? abstract "本章概念清单（8 个，点击查看定义和例子）"
    1. [Shell 脚本](../../appendix/glossary.md#g-Shell-脚本)
    2. [Shebang](../../appendix/glossary.md#g-Shebang)
    3. [变量](../../appendix/glossary.md#g-变量)
    4. [位置参数](../../appendix/glossary.md#g-位置参数)
    5. [退出状态](../../appendix/glossary.md#g-退出状态)
    6. [条件测试](../../appendix/glossary.md#g-条件测试)
    7. [循环](../../appendix/glossary.md#g-循环)
    8. [函数](../../appendix/glossary.md#g-函数)

## 情景导入

上一章结束时，情感分析应用终于上线了。方组长很满意，接着又说：“下个月学院再给我们两台服务器，一台做测试，一台做备用。你把这台的配置在那两台上也做一遍。”

小许翻开自己的笔记：开账号、建共享目录、装软件、建虚拟环境、写服务文件、配 Nginx、开防火墙、设定时备份……整整二十多条命令，中间敲错一条，就得回头一点点找。而且老马还要求每小时检查一次服务器，“总不能每小时都登上去看一眼吧？”

老马笑着说：“把命令写进文件，让电脑替你敲。这就是 **Shell 脚本**。你每天用的 `backup.sh`、第 8 章的 `hog.sh` 都是脚本。学会了它，部署十台服务器和部署一台一样快。”

这一章，小许要从第一个脚本学起，学会用变量、判断、循环和函数让脚本“自己干活”，写一个系统巡检脚本，最后完成全书的综合项目：在一台全新的服务器上，用自己的脚本一键部署星火 AI 应用。

## 10.1 第一个脚本 { #101 }

### 10.1.1 写脚本、运行脚本 { #1011 }

[**Shell 脚本**](../../appendix/glossary.md#g-Shell-脚本 "把一组 Shell 命令按顺序写进文本文件，让 bash 自动逐行执行"){ .term }就是把命令按顺序写进一个文本文件，交给 bash 从上到下逐行执行<sup class="cite">[[1]](#ref10-1)</sup>。在命令行里能敲的命令，都可以写进脚本。小许在服务器上建了一个 `~/scripts` 目录存放脚本，用 vim 写下第一个脚本 `hello.sh`（随书源码 `labs/ch10/hello.sh`）：

```bash
#!/bin/bash
# 我的第一个脚本：打印问候和当前的系统信息
echo "你好，星火小组！"
echo "今天是 $(date +%F)，现在登录的是 $USER"
echo "这台服务器已经运行了：$(uptime -p)"
```

第一行 `#!/bin/bash` 叫 [**Shebang**](../../appendix/glossary.md#g-Shebang "脚本第一行以 #! 开头的那一行，指定用哪个程序来解释执行这个脚本"){ .term }（读作“舍邦”），告诉系统“这个文件要用 `/bin/bash` 来执行”，必须写在**第一行的最开头**。其他以 `#` 开头的行是**注释**，给人看的，bash 会跳过。`.sh` 扩展名只是习惯，方便人认出这是脚本。

运行脚本有三种方法：

```text
xiaoxu@xinghuo:~/scripts$ bash hello.sh
你好，星火小组！
今天是 2026-11-01，现在登录的是 xiaoxu
这台服务器已经运行了：up 1 hour, 16 minutes
xiaoxu@xinghuo:~/scripts$ ./hello.sh
-bash: ./hello.sh: Permission denied
xiaoxu@xinghuo:~/scripts$ chmod +x hello.sh
xiaoxu@xinghuo:~/scripts$ ./hello.sh
你好，星火小组！
今天是 2026-11-01，现在登录的是 xiaoxu
这台服务器已经运行了：up 1 hour, 16 minutes
xiaoxu@xinghuo:~/scripts$ hello.sh
hello.sh: command not found
xiaoxu@xinghuo:~/scripts$ ls -l hello.sh
-rwxr-xr-x 1 xiaoxu xiaoxu 216 Nov  1 15:52 hello.sh
```

| 方法 | 说明 |
|---|---|
| `bash hello.sh` | 让 bash 读这个文件并执行，**不需要执行权限**，最简单 |
| `./hello.sh` | 把脚本当作程序直接运行，需要先 `chmod +x` 加执行权限（第 5 章），系统根据 Shebang 找到 bash |
| `source hello.sh`（或 `. hello.sh`） | 在**当前**的 Shell 里执行，脚本里设置的变量在执行完后还在 |

为什么 `hello.sh` 前面要加 `./`？第 2 章讲过，输入命令名时系统只在 `PATH` 列出的目录里找，当前目录不在其中。`./hello.sh` 明确告诉它“就是当前目录下的这个文件”。把脚本放进 `PATH` 里的目录（如 `/usr/local/bin`，10.11 节的部署脚本就是这样做的），就可以像普通命令一样直接用名字运行。

`bash` 和 `source` 的区别用一个例子就能看清：

```text
xiaoxu@xinghuo:~/scripts$ echo "city=北京" > setcity.sh
xiaoxu@xinghuo:~/scripts$ bash setcity.sh; echo "city 是：$city"
city 是：
xiaoxu@xinghuo:~/scripts$ source setcity.sh; echo "city 是：$city"
city 是：北京
```

`bash setcity.sh` 会开一个新的 bash 进程（子进程，第 7 章）来执行，变量设在子进程里，执行完就没了；`source` 在当前 Shell 里执行，变量留了下来。第 6 章激活虚拟环境用的 `source venv/bin/activate` 就是这个道理：它要修改**当前** Shell 的 `PATH`。平时运行脚本用前两种方法。

### 10.1.2 好脚本的样子 { #1012 }

脚本是写给电脑执行的，也是写给人（包括一个月后的自己）看的。养成这些习惯：

- 第一行写 Shebang，接着用几行注释说明**脚本做什么、怎么用**；
- 要修改的设置（目录、阈值、用户名）集中写在开头的变量里，标上 `← 改这里`；
- 用空行和注释把脚本分成几段，`if`、`for` 里面的内容缩进 4 个空格；
- 变量名用有意义的英文或拼音（`backup_dir` 而不是 `a`）；
- 脚本存成 Unix 格式（10.6 节），文件名不要有空格。

本章所有示例脚本都按这个格式写，可以对照着看<sup class="cite">[[5]](#ref10-5)</sup>。

## 10.2 变量 { #102 }

### 10.2.1 定义和使用变量 { #1021 }

[**变量**](../../appendix/glossary.md#g-变量 "给一个值起的名字，用“名字=值”定义（等号两边不能有空格），用 $名字 取出它的值"){ .term }就是给一个值起个名字，像一个贴了标签的盒子。用 `名字=值` 放进去，用 `$名字` 取出来：

```text
xiaoxu@xinghuo:~/scripts$ name=小许
xiaoxu@xinghuo:~/scripts$ echo $name
小许
xiaoxu@xinghuo:~/scripts$ echo "你好，$name"
你好，小许
xiaoxu@xinghuo:~/scripts$ name = 小许
Command 'name' not found, did you mean:
  command 'lame' from deb lame (3.100-6)
  command 'nam' from deb nam (1.15-6)
  command 'uname' from deb coreutils (9.4-3ubuntu6.2)
  ……
Try: sudo apt install <deb name>
```

**等号两边不能有空格**，这是初学者最常犯的错误。加了空格，bash 会把 `name` 当成一个命令去运行，`=` 和 `小许` 是它的参数，于是报“找不到命令 name”（在脚本里会显示为 `脚本名: line 行号: name: command not found`）。

变量名由字母、数字、下划线组成，不能以数字开头，区分大小写。`$USER`、`$HOME`、`$PATH` 这些大写的是系统预先设置好的环境变量（第 2 章），自己的变量一般用小写，避免冲突。

变量名后面紧跟着字母、数字或下划线时，要用 `${ }` 把名字括起来，否则 bash 不知道名字在哪里结束：

```text
xiaoxu@xinghuo:~/scripts$ file=report
xiaoxu@xinghuo:~/scripts$ echo "旧文件：$file_old"
旧文件：
xiaoxu@xinghuo:~/scripts$ echo "旧文件：${file}_old"
旧文件：report_old
```

`$file_old` 被当成了一个叫 `file_old` 的变量，它没有定义，所以是空的。**用一个没定义的变量不会报错，只会得到空值**，这一点在 10.5 节会看到它的危险。

### 10.2.2 命令替换和算术 { #1022 }

把一条命令的输出放进变量，用 `$(命令)`，叫**命令替换**：

```text
xiaoxu@xinghuo:~/scripts$ today=$(date +%F)
xiaoxu@xinghuo:~/scripts$ echo "今天是 $today"
今天是 2026-11-01
xiaoxu@xinghuo:~/scripts$ file=data-$(date +%F).tar.gz
xiaoxu@xinghuo:~/scripts$ echo $file
data-2026-11-01.tar.gz
xiaoxu@xinghuo:~/scripts$ echo "共有 $(ls | wc -l) 个文件"
共有 15 个文件
```

老教程里常见用反引号 `` `命令` `` 做同样的事（`` echo "今天是 `date +%A`" `` 输出 `今天是 Sunday`），反引号容易和单引号看混，新写的脚本统一用 `$( )`。

做整数运算用 `$(( ))`：

```text
xiaoxu@xinghuo:~/scripts$ count=3
xiaoxu@xinghuo:~/scripts$ echo $((count + 1))
4
```

支持 `+ - * / %`（`/` 是整除，`7 / 2` 得 3；`%` 是求余数）。括号里的变量可以不加 `$`。Shell 只会整数运算，小数要借助 `awk`（第 4 章）。

### 10.2.3 三种引号 { #1023 }

| 写法 | 名称 | 里面的 `$变量`、`$(命令)` | 例子和结果 |
|---|---|---|---|
| `'…'` | 单引号 | **不替换**，原样输出 | `echo '你好，$name'` → `你好，$name` |
| `"…"` | 双引号 | **替换**成值 | `echo "你好，$name"` → `你好，小许` |
| `$(…)` 或 `` `…` `` | 命令替换 | 执行里面的命令，换成它的输出 | `echo "今天是 $(date +%F)"` |

```text
xiaoxu@xinghuo:~/scripts$ echo '你好，$name'
你好，$name
```

使用变量时**习惯性地加上双引号**：`"$file"`。变量的值里有空格时，不加引号会被拆成几个参数（10.2.5 节的例子），文件名有空格时就会出错。

### 10.2.4 `read`：读入用户的输入 { #1024 }

`read` 让脚本停下来等用户输入，存进变量。`-p` 后面是提示文字（随书源码 `labs/ch10/greet.sh`）：

```bash
#!/bin/bash
# greet.sh：读入名字并问候
read -p "请输入你的名字：" name
echo "你好，$name！欢迎加入星火小组。"
```

```text
xiaoxu@xinghuo:~/scripts$ bash greet.sh
请输入你的名字：小周
你好，小周！欢迎加入星火小组。
```

### 10.2.5 位置参数 { #1025 }

运行脚本时跟在后面的参数，在脚本里用 [**位置参数**](../../appendix/glossary.md#g-位置参数 "运行脚本时跟在脚本名后面的参数，在脚本里用 $1、$2 依次取得，$# 是参数个数，$@ 是全部参数"){ .term }取得。`args.sh`（随书源码）把它们都打印出来：

```text
xiaoxu@xinghuo:~/scripts$ cat args.sh
#!/bin/bash
# 演示位置参数和退出状态
echo "脚本名：$0"
echo "第 1 个参数：$1"
echo "第 2 个参数：$2"
echo "参数个数：$#"
echo "全部参数：$@"
xiaoxu@xinghuo:~/scripts$ bash args.sh hello world 123
脚本名：args.sh
第 1 个参数：hello
第 2 个参数：world
参数个数：3
全部参数：hello world 123
xiaoxu@xinghuo:~/scripts$ bash args.sh "hello world" 123
脚本名：args.sh
第 1 个参数：hello world
第 2 个参数：123
参数个数：2
全部参数：hello world 123
```

| 写法 | 含义 |
|---|---|
| `$0` | 脚本自己的名字 |
| `$1`、`$2`……`$9` | 第 1、2……9 个参数（第 10 个起写成 `${10}`） |
| `$#` | 参数的个数 |
| `$@` | 全部参数 |

第二次运行时，`"hello world"` 加了引号，就成了**一个**参数，`$#` 变成 2。这就是 10.2.3 节说“变量加双引号”的原因。

### 10.2.6 退出状态 `$?` { #1026 }

每条命令结束时都会返回一个数字，叫[**退出状态**](../../appendix/glossary.md#g-退出状态 "命令结束时返回的数字，0 表示成功，非 0 表示失败，用 $? 查看"){ .term }：**0 表示成功，非 0 表示失败**（不同的数字代表不同的失败原因）。`$?` 保存的是上一条命令的退出状态：

```text
xiaoxu@xinghuo:~/scripts$ ls /etc/hostname
/etc/hostname
xiaoxu@xinghuo:~/scripts$ echo $?
0
xiaoxu@xinghuo:~/scripts$ ls /etc/nofile
ls: cannot access '/etc/nofile': No such file or directory
xiaoxu@xinghuo:~/scripts$ echo $?
2
xiaoxu@xinghuo:~/scripts$ grep -q xiaoxu /etc/passwd
xiaoxu@xinghuo:~/scripts$ echo $?
0
```

`grep -q`（quiet）什么都不输出，只用退出状态告诉你找没找到：0 是找到了，1 是没找到。脚本里经常这样用。

第 4 章学过的 `&&` 和 `||` 就是根据退出状态工作的：

```text
xiaoxu@xinghuo:~/scripts$ ls /etc/hostname && echo "找到了"
/etc/hostname
找到了
xiaoxu@xinghuo:~/scripts$ ls /etc/nofile 2>/dev/null || echo "没找到"
没找到
```

`命令1 && 命令2`：命令 1 成功（退出状态 0）才执行命令 2；`命令1 || 命令2`：命令 1 失败才执行命令 2。脚本自己也可以用 `exit 数字` 结束并返回退出状态，比如 `exit 1` 表示出错了；不写 `exit` 时，脚本的退出状态就是最后一条命令的退出状态。

!!! warning "考点"
    Shebang 的作用；三种运行方式的区别，`./脚本` 需要执行权限；变量定义时等号两边不能有空格；单引号、双引号、`$( )` 的区别；`$0`、`$1`、`$#`、`$@`、`$?` 的含义；退出状态 0 表示成功。常考“读脚本写输出”和填空题。

## 10.3 条件判断 { #103 }

### 10.3.1 条件测试 `[ ]` { #1031 }

[**条件测试**](../../appendix/glossary.md#g-条件测试 "用 test 或 [ ] 判断文件是否存在、数字大小、字符串是否相等，成立时退出状态为 0"){ .term }用 `test 表达式` 或者更常见的 `[ 表达式 ]` 来写。它什么都不输出，只用退出状态告诉你成立（0）还是不成立（1）：

```text
xiaoxu@xinghuo:~/scripts$ [ -f /etc/passwd ]
xiaoxu@xinghuo:~/scripts$ echo $?
0
xiaoxu@xinghuo:~/scripts$ [ -d /nodir ]
xiaoxu@xinghuo:~/scripts$ echo $?
1
xiaoxu@xinghuo:~/scripts$ [ 5 -gt 3 ] && echo "5 比 3 大"
5 比 3 大
xiaoxu@xinghuo:~/scripts$ [ "$name" = "小许" ] && echo "是小许"
是小许
xiaoxu@xinghuo:~/scripts$ [ -z "$nothing" ] && echo "变量 nothing 是空的"
变量 nothing 是空的
```

常用的测试分三类，**闭卷必考**<sup class="cite">[[3]](#ref10-3)</sup>：

| 类别 | 写法 | 成立的条件 |
|---|---|---|
| 文件 | `-e 文件` | 存在（不管是文件还是目录） |
| | `-f 文件` | 存在，并且是普通文件 |
| | `-d 目录` | 存在，并且是目录 |
| | `-r`、`-w`、`-x 文件` | 当前用户可读、可写、可执行 |
| | `-s 文件` | 存在，并且不是空文件 |
| 数字 | `a -eq b`、`a -ne b` | 等于、不等于（equal、not equal） |
| | `a -gt b`、`a -ge b` | 大于、大于或等于（greater than、greater or equal） |
| | `a -lt b`、`a -le b` | 小于、小于或等于（less than、less or equal） |
| 字符串 | `"$a" = "$b"`、`"$a" != "$b"` | 相等、不相等 |
| | `-z "$a"`、`-n "$a"` | 为空（zero）、不为空（non-zero） |
| 组合 | `! 条件` | 取反：条件不成立时成立 |

注意数字比较用 `-gt` 这样的字母，**不能**用 `>`（`>` 在 Shell 里是重定向，会创建一个文件！）；字符串比较用 `=`。

方括号的写法特别容易出错，三条规矩：

```text
xiaoxu@xinghuo:~/scripts$ [ -f /etc/passwd]
-bash: [: missing `]'
xiaoxu@xinghuo:~/scripts$ [5 -gt 3 ]
[5: command not found
xiaoxu@xinghuo:~/scripts$ [ $nothing = abc ]
-bash: [: =: unary operator expected
```

1. **`[` 后面、`]` 前面都必须有空格**。`[` 其实是一个命令（和 `test` 一样），`]` 是它的最后一个参数，所以必须用空格隔开。第一条缺了 `]` 前的空格，`/etc/passwd]` 被当成一个整体；第二条 `[5` 被当成了一个叫 `[5` 的命令。
2. **变量要加双引号**。第三条 `$nothing` 是空的，不加引号就什么都没剩下，`[ = abc ]` 少了一边，报 `unary operator expected`。写成 `[ "$nothing" = abc ]` 就没问题。
3. 运算符两边也要有空格：`[ "$a"="$b" ]` 是错的。

bash 还支持双方括号 `[[ ]]`，变量不加引号也不会出错，还能用 `&&`、`||` 组合条件。本书统一用最通用的 `[ ]`，考试也以它为主。

### 10.3.2 `if`：如果……就…… { #1032 }

`if` 根据条件测试的结果决定执行哪一部分。小许写了一个检查今天备份有没有完成的脚本：

```text
xiaoxu@xinghuo:~/scripts$ cat backup_check.sh
#!/bin/bash
# 检查今天的备份是否已经完成
file=/backup/data-$(date +%F).tar.gz
if [ -f "$file" ]; then
    echo "今天的备份已完成：$file"
else
    echo "警告：今天还没有备份！"
fi
xiaoxu@xinghuo:~/scripts$ bash backup_check.sh
警告：今天还没有备份！
xiaoxu@xinghuo:~/scripts$ bash backup.sh
2026-11-01 15:57:55 备份完成：/backup/data-2026-11-01.tar.gz（56K）
xiaoxu@xinghuo:~/scripts$ bash backup_check.sh
今天的备份已完成：/backup/data-2026-11-01.tar.gz
```

格式要点：`if 条件; then` …… `else` …… `fi`（`fi` 是 `if` 倒过来写，表示结束）。`then` 可以写在下一行，写在同一行时前面要加分号。`else` 部分不需要时可以省略。

`if` 后面其实可以放**任何命令**，根据它的退出状态判断。`[ ]` 只是最常用的一种，也可以直接写 `if grep -q xiaoxu /etc/passwd; then`、`if systemctl is-active --quiet nginx; then`。

多种情况用 `elif`（else if）。`disk_level.sh` 根据使用率分成三档：

```bash
#!/bin/bash
# 判断某个目录所在分区的使用率等级。用法：bash disk_level.sh 目录
dir=${1:-/}                 # 没给参数时默认检查 /
use=$(df --output=pcent "$dir" | tail -1 | tr -d ' %')
if [ "$use" -ge 90 ]; then
    echo "$dir 已用 $use%：危险，马上清理！"
elif [ "$use" -ge 80 ]; then
    echo "$dir 已用 $use%：警告，注意清理"
else
    echo "$dir 已用 $use%：正常"
fi
```

```text
xiaoxu@xinghuo:~/scripts$ bash disk_level.sh
/ 已用 26%：正常
xiaoxu@xinghuo:~/scripts$ bash disk_level.sh /models
/models 已用 37%：正常
```

两处新写法：`${1:-/}` 表示“`$1` 为空时用 `/` 代替”，给参数设默认值；`df --output=pcent` 只输出使用率一列，`tail -1` 去掉标题行，`tr -d ' %'` 删掉空格和百分号，剩下纯数字，才能用 `-ge` 比较。条件从上往下检查，第一个成立的分支执行后就跳到 `fi`，所以要先判断 90 再判断 80。

### 10.3.3 `case`：多选一 { #1033 }

根据一个值选择不同的操作，用 `case` 比一连串 `elif` 清楚。小许写了一个管理应用的小工具 `app.sh`：

```bash
#!/bin/bash
# 星火应用管理小工具。用法：bash app.sh start|stop|restart|status
case "$1" in
    start|stop|restart)
        sudo systemctl "$1" xinghuo
        echo "已执行 $1，当前状态：$(systemctl is-active xinghuo)"
        ;;
    status)
        systemctl status xinghuo --no-pager | head -3
        ;;
    *)
        echo "用法：bash $0 start|stop|restart|status"
        exit 1
        ;;
esac
```

```text
xiaoxu@xinghuo:~/scripts$ bash app.sh status
● xinghuo.service - Xinghuo sentiment analysis app
     Loaded: loaded (/etc/systemd/system/xinghuo.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-11-01 15:30:42 CST; 27min ago
xiaoxu@xinghuo:~/scripts$ bash app.sh restart
已执行 restart，当前状态：active
xiaoxu@xinghuo:~/scripts$ bash app.sh reload
用法：bash app.sh start|stop|restart|status
xiaoxu@xinghuo:~/scripts$ echo $?
1
```

格式要点：`case 值 in`，每个分支是 `模式)` …… `;;`，最后 `esac`（`case` 倒过来）结束。模式里 `|` 表示“或”，`*` 能匹配任何值，放在最后当“其他情况”。值和模式从上往下比较，第一个对上的分支执行后就结束。参数不对时输出用法并 `exit 1`，是写脚本的好习惯。

!!! warning "考点"
    文件测试 `-e`、`-f`、`-d`、`-r`、`-w`、`-x`，数字比较 `-eq`、`-ne`、`-gt`、`-ge`、`-lt`、`-le`，字符串 `=`、`!=`、`-z`、`-n`；`[ ]` 内侧必须有空格；`if … then … elif … else … fi` 和 `case … in … ;; esac` 的格式。

## 10.4 循环 { #104 }

[**循环**](../../appendix/glossary.md#g-循环 "让一段命令重复执行：for 依次处理列表里的每一项，while 在条件成立时一直执行"){ .term }让一段命令重复执行，这是脚本比手工敲命令强大的地方：处理 100 个文件和处理 1 个文件，脚本一样长。

### 10.4.1 `for`：挨个处理 { #1041 }

`for 变量 in 列表; do …… done`：从列表里依次取出每一项放进变量，执行一遍 `do` 和 `done` 之间的命令。可以直接在命令行里试（写在一行时用分号隔开）：

```text
xiaoxu@xinghuo:~/scripts$ for svc in ssh nginx xinghuo; do echo "$svc：$(systemctl is-active $svc)"; done
ssh：active
nginx：active
xinghuo：active
```

列表可以是直接写出来的几个词，也可以是通配符（第 3 章）匹配到的文件，或者 `{1..3}` 这样的数字范围：

```text
xiaoxu@xinghuo:~/scripts$ for f in ~/xinghuo/data/reviews/*.csv; do echo "$f 有 $(wc -l < "$f") 行"; done
/home/xiaoxu/xinghuo/data/reviews/new_reviews_01.csv 有 1 行
/home/xiaoxu/xinghuo/data/reviews/new_reviews_02.csv 有 1 行
/home/xiaoxu/xinghuo/data/reviews/new_reviews_03.csv 有 1 行
/home/xiaoxu/xinghuo/data/reviews/new_reviews_04.csv 有 1 行
xiaoxu@xinghuo:~/scripts$ for i in {1..3}; do echo "第 $i 次检查"; done
第 1 次检查
第 2 次检查
第 3 次检查
```

写在脚本里时，习惯分成几行并缩进：

```bash
for f in ~/xinghuo/data/reviews/*.csv; do
    echo "$f 有 $(wc -l < "$f") 行"
done
```

处理文件时，变量 `"$f"` 一定加双引号，文件名有空格也不会出错。批量改名、批量压缩、批量检查服务，都是 `for` 的典型用法。

### 10.4.2 `while`：条件成立就一直做 { #1042 }

`while 条件; do …… done`：每次先检查条件，成立就执行一遍，再回来检查，直到条件不成立。部署时常要“等应用启动好再继续”，小许这样写（`break` 表示立即跳出循环）：

```text
xiaoxu@xinghuo:~/scripts$ sudo systemctl stop xinghuo
xiaoxu@xinghuo:~/scripts$ n=1; while [ $n -le 3 ]; do echo "第 $n 次尝试连接应用"; curl -fs localhost/health && break; sleep 1; n=$((n + 1)); done
第 1 次尝试连接应用
第 2 次尝试连接应用
第 3 次尝试连接应用
xiaoxu@xinghuo:~/scripts$ sudo systemctl start xinghuo; sleep 3
xiaoxu@xinghuo:~/scripts$ n=1; while [ $n -le 3 ]; do echo "第 $n 次尝试连接应用"; curl -fs localhost/health && break; sleep 1; n=$((n + 1)); done
第 1 次尝试连接应用
{"model":"v2","pid":6737,"status":"ok"}
```

写成多行就是：

```bash
n=1
while [ $n -le 3 ]; do
    echo "第 $n 次尝试连接应用"
    curl -fs localhost/health && break     # 连上了就跳出循环
    sleep 1
    n=$((n + 1))                           # 计数器加 1，忘了写就停不下来
done
```

应用停止时三次都失败，循环因为 `n` 变成 4 而结束；应用启动后第一次就连上了，`curl` 成功（`-f` 表示服务器返回错误页时算失败），`&& break` 跳出循环。**while 循环里一定要有让条件最终不成立的语句**（这里是 `n=$((n + 1))`），否则就成了停不下来的“死循环”，只能按 `Ctrl+C` 结束。

### 10.4.3 逐行读文件：`while read` { #1043 }

`while read -r 变量; do …… done < 文件` 一次读一行，是处理名单、配置的标准写法（`-r` 让反斜杠保持原样，习惯加上）：

```text
xiaoxu@xinghuo:~/scripts$ cat users.txt
# 星火小组新成员名单（实验 10-3）
xiaoli
xiaozhou
xiaochen

xiaowang
xiaoxu@xinghuo:~/scripts$ while read -r name; do echo "读到：[$name]"; done < users.txt
读到：[# 星火小组新成员名单（实验 10-3）]
读到：[xiaoli]
读到：[xiaozhou]
读到：[xiaochen]
读到：[]
读到：[xiaowang]
```

注释行和空行也被读了进来。批量开账号时要跳过它们，用 `continue`：**跳过这一次，直接开始下一次循环**。实验 10-3 的 `add_users.sh` 就是这样写的：

```bash
while read -r name; do
    case "$name" in
        ""|\#*) continue ;;                 # 空行和 # 开头的行，跳过
    esac
    ……                                      # 建账号
done < "$1"
```

`break` 和 `continue` 的区别：`break` 是“不干了，离开循环”，`continue` 是“这个不要，下一个”。

下面的动画可以一行一行地执行几个小脚本，看变量和输出怎样变化。试着在点“下一步”之前，先猜一猜下一步会高亮哪一行。

<iframe class="sim-frame" src="../../sims/script-stepper/main.html" height="640" loading="lazy" title="脚本单步执行器"></iframe>

动画：脚本单步执行器。选择“变量与 if”“for 循环累加”“while 与 case”“函数”之一，逐步执行，观察高亮的行、变量表、bash -x 的输出和终端输出。
{ .sim-caption }

## 10.5 函数与错误处理 { #105 }

### 10.5.1 函数 { #1051 }

脚本里反复出现的一段命令，可以写成[**函数**](../../appendix/glossary.md#g-函数 "给一段命令起个名字，以后用名字调用，可以带参数，避免重复书写"){ .term }：起个名字，以后用名字调用。定义的格式是 `名字() { 命令; }`：

```text
xiaoxu@xinghuo:~/scripts$ log() { echo "[$(date +%T)] $1"; }
xiaoxu@xinghuo:~/scripts$ log "开始备份"
[15:59:01] 开始备份
xiaoxu@xinghuo:~/scripts$ log "备份完成"
[15:59:03] 备份完成
```

在函数里，`$1`、`$2`、`$#` 指的是**调用函数时**给的参数，不是脚本的参数。函数要先定义再调用，所以通常写在脚本的前面。脚本里写成多行：

```bash
log() {
    echo "[$(date +%T)] $1"
}
```

函数可以用 `return 数字` 返回退出状态（0 表示成功），调用者用 `if 函数名; then` 判断。10.11 节的部署脚本用 `log`、`ok`、`skip` 三个函数统一输出格式，读起来很清楚。

### 10.5.2 出错了怎么办：`set -e` { #1052 }

默认情况下，**脚本中某条命令失败了，bash 会接着执行下一条**。大多数时候这没什么，但有时候很危险。看这个清理脚本 `cleanup.sh`：

```text
xiaoxu@xinghuo:~/scripts$ cat cleanup.sh
#!/bin/bash
# 进入临时目录，准备清理（演示：cd 失败后会发生什么）
cd ~/xinghuo/tmp_not_exist
echo "当前目录：$(pwd)，准备删除这里的所有文件……"
xiaoxu@xinghuo:~/scripts$ bash cleanup.sh
cleanup.sh: line 3: cd: /home/xiaoxu/xinghuo/tmp_not_exist: No such file or directory
当前目录：/home/xiaoxu/scripts，准备删除这里的所有文件……
```

`cd` 失败了，脚本却照样往下走，而此时所在的目录是 `~/scripts`！如果第 4 行是 `rm -rf *`，删掉的就是小许所有的脚本。这类事故在真实工作中发生过很多次。在脚本开头加上 `set -e`，任何一条命令失败，脚本立即停止：

```text
xiaoxu@xinghuo:~/scripts$ sed -i "2a set -e" cleanup.sh
xiaoxu@xinghuo:~/scripts$ head -3 cleanup.sh
#!/bin/bash
# 进入临时目录，准备清理（演示：cd 失败后会发生什么）
set -e
xiaoxu@xinghuo:~/scripts$ bash cleanup.sh
cleanup.sh: line 4: cd: /home/xiaoxu/xinghuo/tmp_not_exist: No such file or directory
xiaoxu@xinghuo:~/scripts$ echo $?
1
```

（`sed -i "2a 内容"` 表示在第 2 行后面追加一行，第 4 章学过 sed 的替换，这是它的另一种用法。）

部署这类“一步错、步步错”的脚本，开头通常写成 `set -euo pipefail`：

| 选项 | 作用 |
|---|---|
| `-e` | 任何命令失败就停止（作为 `if` 条件的命令、`&&` 左边的命令等除外，它们的失败是“预料之中”的） |
| `-u` | 用到没定义的变量就报错停止，防止空变量闯祸（10.10 节有例子） |
| `-o pipefail` | 管道中任何一个命令失败，整个管道都算失败（默认只看最后一个） |

不想让某条命令的失败中止脚本，写成 `命令 || true`；想在失败时给出提示再退出，写成：

```bash
cd "$dir" || { echo "进不去目录 $dir"; exit 1; }
```

!!! danger "小心：脚本里的 rm"
    脚本是自动执行的，没有人在旁边确认。脚本里的 `rm -rf` 尤其要小心：① 开头加 `set -euo pipefail`；② 删除前判断目录确实存在、变量不为空；③ 先用 `ls` 或 `find … -print` 把要删的东西列出来看看，确认无误再改成删除；④ 绝不写 `rm -rf $变量/*` 这种变量为空时会变成 `rm -rf /*` 的语句。

## 10.6 调试脚本 { #106 }

### 10.6.1 `bash -x`：看脚本一步步怎么执行 { #1061 }

脚本结果不对，又看不出哪里错了，用 `bash -x 脚本` 运行：执行每一条命令之前，先把**替换好变量之后**的命令打印出来，前面带 `+` 号：

```text
xiaoxu@xinghuo:~/scripts$ bash -x backup_check.sh
++ date +%F
+ file=/backup/data-2026-11-01.tar.gz
+ '[' -f /backup/data-2026-11-01.tar.gz ']'
+ echo 今天的备份已完成：/backup/data-2026-11-01.tar.gz
今天的备份已完成：/backup/data-2026-11-01.tar.gz
```

`++` 表示命令替换 `$( )` 里面执行的命令；`+ file=…` 能看到变量最终得到的值；`+ '[' -f … ']'` 能看到测试实际比较的是什么。不带 `+` 的行是脚本正常的输出。变量是不是空的、条件比的是不是你以为的值，一眼就能看出来。只想调试脚本中的一段，在那段前后写 `set -x` 和 `set +x`。

### 10.6.2 Windows 写的脚本运行出错 { #1062 }

小周在 Windows 的记事本里写了一个脚本，传到服务器上运行，出现了奇怪的错误：

```text
xiaoxu@xinghuo:~/scripts$ bash win.sh
win.sh: line 3: $'\r': command not found
开始备份
xiaoxu@xinghuo:~/scripts$ chmod +x win.sh; ./win.sh
-bash: ./win.sh: cannot execute: required file not found
xiaoxu@xinghuo:~/scripts$ file win.sh
win.sh: Bourne-Again shell script, Unicode text, UTF-8 text executable, with CRLF line terminators
```

原因是**换行符不同**：Windows 的每行末尾是两个字符“回车 + 换行”（CRLF，`\r\n`），Linux 只有“换行”（LF，`\n`）。多出来的 `\r` 被 bash 当成了命令的一部分：空行变成了一个叫 `\r` 的命令；第一行变成了 `#!/bin/bash\r`，系统去找一个叫 `bash\r` 的程序，当然找不到。`file` 命令显示的 `with CRLF line terminators` 就是证据。去掉 `\r`：

```text
xiaoxu@xinghuo:~/scripts$ sed -i 's/\r$//' win.sh
xiaoxu@xinghuo:~/scripts$ file win.sh
win.sh: Bourne-Again shell script, Unicode text, UTF-8 text executable
xiaoxu@xinghuo:~/scripts$ bash win.sh
开始备份
```

也可以安装 `dos2unix` 工具（`sudo apt install dos2unix`）后运行 `dos2unix win.sh`。在 Windows 上写脚本，推荐用 VS Code，在窗口右下角把 `CRLF` 点成 `LF` 再保存。

### 10.6.3 `shellcheck`：脚本体检 { #1063 }

`shellcheck` 是一个检查 Shell 脚本常见错误的工具<sup class="cite">[[4]](#ref10-4)</sup>，`sudo apt install shellcheck` 安装。它能发现变量没加引号、`cd` 没检查是否成功、`[ ]` 写错等几百种问题，每条都给出编号（如 `SC2086`）和改法，用法见 10.10 节。写完重要的脚本，先让它“体检”一遍。

### 10.6.4 常见错误 { #1064 }

| 现象 | 原因 | 改法 |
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

## 10.7 读懂别人的脚本 { #107 }

工作中，读脚本的时候比写脚本多：同事留下的、软件自带的、网上找到的。读脚本的方法是**从上往下，一段一段地问“这里在做什么”**<sup class="cite">[[2]](#ref10-2)</sup>。以第 7 章每天凌晨运行的备份脚本 `labs/ch07/backup.sh` 为例：

```bash
#!/bin/bash
# 星火小组数据备份脚本（第 7 章实验 7-3 使用，第 10 章会学习怎样写这样的脚本）
# 把 ~/xinghuo/data 打包到 /backup，文件名带日期；删除 7 天前的旧备份。
SRC_DIR=/home/xiaoxu/xinghuo        # ← 改这里：换成你的用户名
DEST=/backup
FILE=$DEST/data-$(date +%F).tar.gz

tar czf "$FILE" -C "$SRC_DIR" data
echo "$(date '+%F %T') 备份完成：$FILE（$(du -h "$FILE" | cut -f1)）"
find "$DEST" -name 'data-*.tar.gz' -mtime +7 -print -delete
```

| 行 | 在做什么 |
|---|---|
| 第 1 行 | Shebang：用 bash 执行 |
| 第 2～3 行 | 注释：用途是把数据目录打包备份，并删除 7 天前的旧备份 |
| 第 4～6 行 | 三个变量：要备份的目录、备份存放的目录、备份文件名（`$(date +%F)` 让文件名带上当天日期，如 `data-2026-11-01.tar.gz`）。用到的目录集中写在开头，换一台机器只改这里 |
| 第 8 行 | `tar czf` 打包压缩（第 3 章）；`-C "$SRC_DIR"` 先进入那个目录再打包 `data`，这样压缩包里的路径是 `data/…` 而不是一长串绝对路径 |
| 第 9 行 | 输出一行日志：时间、文件名，以及 `du -h` 得到的大小（`cut -f1` 只取第一列）。cron 运行时这行会写进日志文件（第 7 章） |
| 第 10 行 | `find` 找出 `/backup` 下 7 天前的旧备份，`-print` 先打印出名字，`-delete` 删除（第 8 章），这样备份不会无限增长 |

只有 6 行有效命令，却把第 3、7、8 章的知识都用上了。读懂一个脚本，往往能顺便学到好几种用法。

!!! danger "小心：网上的“一键安装”脚本"
    很多软件的官网给出 `curl -fsSL https://某网站/install.sh | bash` 这样的安装方法：下载一个脚本，直接交给 bash 执行，执行前你连看一眼的机会都没有。在服务器上，更稳妥的做法是先下载、再阅读、后运行：`curl -fsSL -o install.sh https://某网站/install.sh`，`less install.sh` 读一遍（至少看看它会删什么、改什么、从哪里下载），确认没问题再 `bash install.sh`。

## 10.8 实战：系统巡检脚本 { #108 }

老马要求每小时检查一次服务器：硬盘快满了没有、内存够不够、负载高不高、关键服务还在不在。把第 7、8 章的命令组合起来，就是巡检脚本 `check.sh`（随书源码 `labs/ch10/check.sh`）：

```bash
#!/bin/bash
# 星火服务器巡检脚本（第 10 章实验 10-1）
# 检查磁盘、内存、负载和关键服务，超过阈值时输出“警告”。
# 用法：bash check.sh
# 退出状态：0 表示一切正常，1 表示发现问题（方便 cron 或其他脚本判断）

DISK_LIMIT=80                  # ← 可以改：磁盘使用率超过多少（%）报警
MEM_LIMIT=300                  # ← 可以改：可用内存少于多少（MB）报警
SERVICES="ssh nginx xinghuo"   # ← 可以改：要检查的服务，用空格隔开
DIRS="/ /data /models"         # ← 可以改：要检查的目录（不存在的会跳过）

warn=0                         # 发现的问题个数

echo "===== 星火服务器巡检 $(date '+%F %T') ====="

# 1. 磁盘使用率
for dir in $DIRS; do
    if [ ! -d "$dir" ]; then
        continue
    fi
    use=$(df --output=pcent "$dir" | tail -1 | tr -d ' %')
    if [ "$use" -ge "$DISK_LIMIT" ]; then
        echo "[警告] 磁盘 $dir 已用 ${use}%，超过 ${DISK_LIMIT}%"
        warn=$((warn + 1))
    else
        echo "[正常] 磁盘 $dir 已用 ${use}%"
    fi
done

# 2. 可用内存
avail=$(free -m | awk '/^Mem:/ {print $7}')
if [ "$avail" -lt "$MEM_LIMIT" ]; then
    echo "[警告] 可用内存只剩 ${avail} MB"
    warn=$((warn + 1))
else
    echo "[正常] 可用内存 ${avail} MB"
fi

# 3. 负载：1 分钟平均负载的整数部分和 CPU 核心数比较
load=$(cut -d ' ' -f 1 /proc/loadavg)
cores=$(nproc)
if [ "${load%.*}" -ge "$cores" ]; then
    echo "[警告] 负载 $load，CPU 只有 $cores 核"
    warn=$((warn + 1))
else
    echo "[正常] 负载 $load（$cores 核）"
fi

# 4. 关键服务
for svc in $SERVICES; do
    if systemctl is-active --quiet "$svc"; then
        echo "[正常] 服务 $svc 正在运行"
    else
        echo "[警告] 服务 $svc 没有运行"
        warn=$((warn + 1))
    fi
done

# 5. 汇总
if [ "$warn" -eq 0 ]; then
    echo "巡检结果：一切正常"
    exit 0
else
    echo "巡检结果：发现 $warn 个问题，请处理！"
    exit 1
fi
```

脚本的结构很清楚：开头是可以修改的设置，中间四段分别检查一项，每发现一个问题 `warn` 加 1，最后汇总并用退出状态报告结果。几处值得注意的写法：

- `free -m | awk '/^Mem:/ {print $7}'`：`free -m` 以 MB 为单位，`Mem:` 那一行的第 7 列就是 available（第 8 章 8.5.3 节）；
- `/proc/loadavg` 的第 1 个数是 1 分钟平均负载（第 8 章 8.5.5 节）；`${load%.*}` 去掉小数点及后面的部分，`0.30` 变成 `0`，因为 `[ ]` 只能比较整数；
- `systemctl is-active --quiet`：不输出任何内容，只用退出状态表示服务是否在运行，正好给 `if` 用。

运行一下，再故意停掉应用试试：

```text
xiaoxu@xinghuo:~/scripts$ bash check.sh
===== 星火服务器巡检 2026-11-01 15:59:39 =====
[正常] 磁盘 / 已用 26%
[正常] 磁盘 /data 已用 1%
[正常] 磁盘 /models 已用 37%
[正常] 可用内存 2432 MB
[正常] 负载 0.30（4 核）
[正常] 服务 ssh 正在运行
[正常] 服务 nginx 正在运行
[正常] 服务 xinghuo 正在运行
巡检结果：一切正常
xiaoxu@xinghuo:~/scripts$ echo $?
0
xiaoxu@xinghuo:~/scripts$ sudo systemctl stop xinghuo
xiaoxu@xinghuo:~/scripts$ bash check.sh
===== 星火服务器巡检 2026-11-01 15:59:46 =====
……（磁盘、内存、负载三项同上，省略）
[正常] 服务 ssh 正在运行
[正常] 服务 nginx 正在运行
[警告] 服务 xinghuo 没有运行
巡检结果：发现 1 个问题，请处理！
xiaoxu@xinghuo:~/scripts$ echo $?
1
xiaoxu@xinghuo:~/scripts$ sudo systemctl start xinghuo
```

最后让 cron 每小时整点运行一次，结果追加到日志里（第 7 章）。这里没有用 `crontab -e` 打开编辑器，而是用一行命令把新任务追加到现有的任务后面：

```text
xiaoxu@xinghuo:~/scripts$ chmod +x check.sh
xiaoxu@xinghuo:~/scripts$ (crontab -l 2>/dev/null; echo "0 * * * * /home/xiaoxu/scripts/check.sh >> /home/xiaoxu/xinghuo/logs/check.log 2>&1") | crontab -
xiaoxu@xinghuo:~/scripts$ crontab -l
0 * * * * /home/xiaoxu/scripts/check.sh >> /home/xiaoxu/xinghuo/logs/check.log 2>&1
```

`( … )` 里先列出原有的任务，再加上新的一行，一起通过管道交给 `crontab -`（从标准输入读取，整体替换任务表）。这种写法适合放进部署脚本，不需要人去操作编辑器。以后用 `grep 警告 ~/xinghuo/logs/check.log` 就能看到历史上所有的异常。

!!! cert "证书考点 · HCIA-openEuler · Shell 脚本"
    Shell 脚本的结构（Shebang、注释）、执行方式和执行权限；变量、引号、位置参数、退出状态；条件测试和 `if`、`case`；`for`、`while` 循环；函数；脚本编写规范和调试方法（`bash -x`）。openEuler 的默认 Shell 也是 bash，本章的脚本可以直接在 openEuler 上运行（只需把 `apt-get` 换成 `dnf`、`ufw` 换成 `firewall-cmd`）。详见[证书考点对照](../../certificate.md)。

## 10.9 本章常见问题对照 { #109 }

语法错误见 10.6.4 节，这里是写脚本、用脚本时的其他常见问题。

| 现象 | 原因 | 解决 |
|---|---|---|
| 脚本运行到一半卡住不动 | 在等 `read` 的输入，或 `sudo` 在等密码，或 `while` 成了死循环 | 看看光标处有没有提示；死循环按 `Ctrl+C`，检查循环变量有没有改变 |
| `source` 运行后，当前终端被关掉了 | 脚本里有 `exit`，`source` 在当前 Shell 执行，`exit` 退出的就是当前 Shell | 这类脚本用 `bash 脚本` 运行 |
| 用 `bash 脚本` 设置的变量、`cd` 的目录，回到命令行就没了 | 脚本在子进程里运行，不影响当前 Shell | 需要保留时用 `source`；一般不需要 |
| 部署脚本报 `Permission denied`，或提示“请用 sudo 运行” | 要改系统配置，需要 root 权限 | `sudo bash 脚本`；脚本里用 `[ "$(id -u)" -ne 0 ]` 检查 |
| `sudo bash 脚本` 后，文件的主人变成了 root | 脚本以 root 身份创建了文件 | 用 `chown` 改回，或用 `sudo -u 用户 命令` 以普通用户身份执行（10.11 节） |
| cron 里的脚本没执行，或执行结果不对 | 没有执行权限，路径是相对的，或 cron 里 `PATH` 很短 | `chmod +x`；脚本里全部用绝对路径；把输出重定向到日志文件查看报错 |
| `for f in *.csv` 在没有 csv 文件时，`$f` 的值是 `*.csv` | 通配符匹配不到时保持原样 | 循环里先用 `[ -e "$f" ]` 判断，不存在就 `continue` |
| 第二次运行部署脚本报“已存在”而中止 | 脚本没考虑重复运行 | 做每一步之前先判断（`id 用户`、`getent group 组`、`[ -d 目录 ]`），已经做过就跳过 |

## 10.10 AI 与 Linux：审查 AI 写的脚本 { #1010 }

现在很多人让大模型写脚本，几秒钟就能得到一段看起来很专业的代码。但是脚本会**自动、批量、以你的权限**执行，AI 写错一个字符，后果可能比你自己敲错一条命令严重得多。小周请 AI“写个脚本，删除检查点目录里的旧检查点和临时文件”，得到了这个（随书源码 `labs/ch10/ai_clean.sh`，**不要运行**）：

```bash
#!/bin/bash
# 清理旧检查点（某 AI 助手根据“帮我写个脚本删除旧检查点和临时文件”生成）
# 第 10 章 10.10 节用来练习审查，未经修改不要运行！
CKPT_DIR=$1
cd $CKPT_DIR
rm -rf $CKPT_DIR/*.pt
find / -name "*.tmp" -mtime +7 -exec rm -f {} \;
echo "清理完成"
```

老马让小许按下面的清单逐行审查：

| 审查的问题 | 这个脚本 |
|---|---|
| ① 它会删除、修改哪些东西？范围对不对？ | 第 6 行删除目录里**所有**的 `.pt`，不只是“旧的”；第 7 行在**整个系统**（`find /`）里找 7 天前的 `.tmp` 并删除，远远超出了“检查点目录”，用 sudo 运行时连系统和别人的文件都会删 |
| ② 变量为空会怎样？ | 忘了给参数时 `CKPT_DIR` 是空的：`cd` 回到家目录，第 6 行变成 `rm -rf /*.pt` |
| ③ 某一步失败了会怎样？ | `cd` 失败后脚本照样往下执行，在错误的目录里删除 |
| ④ 变量有没有加引号？ | 都没加，目录名有空格就会出错 |
| ⑤ 能不能先“演习”一遍？ | 没有任何确认或预览，一运行就删 |

再让 `shellcheck` 检查一遍：

```text
xiaoxu@xinghuo:~/scripts$ shellcheck ai_clean.sh

In ai_clean.sh line 5:
cd $CKPT_DIR
^----------^ SC2164 (warning): Use 'cd ... || exit' or 'cd ... || return' in case cd fails.
   ^-------^ SC2086 (info): Double quote to prevent globbing and word splitting.

Did you mean:
cd "$CKPT_DIR" || exit


In ai_clean.sh line 6:
rm -rf $CKPT_DIR/*.pt
       ^-------^ SC2086 (info): Double quote to prevent globbing and word splitting.

Did you mean:
rm -rf "$CKPT_DIR"/*.pt

For more information:
  https://www.shellcheck.net/wiki/SC2164 -- Use 'cd ... || exit' or 'cd ... |...
  https://www.shellcheck.net/wiki/SC2086 -- Double quote to prevent globbing ...
```

它发现了第 ③、④ 条问题（`cd` 失败没处理、变量没加引号），却没有发现最危险的第 ① 条：`find /` 删除整个系统的临时文件，从语法上看完全正确。**工具只能检查写法，检查不了意图**，“它到底要删什么”只能由人来判断。

小许改写后的版本（随书源码 `labs/ch10/clean_safe.sh`）：

```bash
#!/bin/bash
# 清理旧检查点（审查、修改后的版本）
set -euo pipefail
CKPT_DIR=${1:?用法：bash clean_safe.sh 检查点目录}
if [ ! -d "$CKPT_DIR" ]; then
    echo "目录不存在：$CKPT_DIR"
    exit 1
fi
# 先只列出 30 天前的检查点，确认无误后再把 -print 改成 -delete
find "$CKPT_DIR" -name "*.pt" -mtime +30 -print
```

```text
xiaoxu@xinghuo:~/scripts$ bash clean_safe.sh
clean_safe.sh: line 4: 1: 用法：bash clean_safe.sh 检查点目录
xiaoxu@xinghuo:~/scripts$ bash clean_safe.sh ~/xinghuo/ckpt
目录不存在：/home/xiaoxu/xinghuo/ckpt
xiaoxu@xinghuo:~/scripts$ bash clean_safe.sh ~/xinghuo/checkpoints
xiaoxu@xinghuo:~/scripts$ shellcheck clean_safe.sh && echo "没有发现问题"
没有发现问题
```

`${1:?提示}` 表示“`$1` 为空就输出提示并退出”；目录不存在也会停下；范围限定在检查点目录内，只处理 30 天前的 `.pt`，而且先只列出不删除。第三次运行没有输出，是因为第 8 章已经清理过旧检查点，现在没有 30 天前的了，这正是“先演习”的意义：确认它会删什么（这次是什么都不删）之后，再决定要不要真的删。

使用 AI 写脚本的原则：

1. **说清楚范围**：告诉它目录、条件、“只删 30 天前的 .pt”，并要求“先列出、不要直接删除”；
2. **逐行读懂再运行**，看不懂的地方让 AI 解释，或者查 `man`；
3. **先在测试目录、测试机器上跑**，用 `bash -x` 看它实际执行了什么；
4. 用 `shellcheck` 检查写法，但不要指望它检查意图；
5. 永远不要用 `sudo` 运行没读懂的脚本。

??? microvideo "思维工具微课｜脚本写完，就算完成了吗？　4 分 26 秒"

    <video class="mv-video" controls preload="none" playsinline poster="../../assets/video/l5.jpg">
      <source src="../../assets/video/l5.mp4" type="video/mp4">
    </video>

    **这一集的思维工具：验收标准先行。** 什么时候用：写会自动运行的东西。怎么用：先写检查，含出错的情况。局限：想不到的情况查不出。

    **看完选两件做：**

    - 玩一玩：给巡检脚本加检查。
    - 审一审 AI：用三条检查试它的脚本。
    - 想一想自己：哪件事只想过顺利时。

    <p class="mv-note">本片配音和部分画面由 AI 生成。</p>

## 10.11 综合项目：星火 AI 应用上线 { #10-11 }

### 10.11.1 上线清单 { #10111 }

学院的两台新服务器到了，装好了 Ubuntu 24.04，网络中心给第一台起名 xinghuo-02，公网地址 203.0.113.11。小许把前面九章做过的事情整理成一张上线清单：

| 序号 | 任务 | 关键命令或文件 | 来自 |
|---|---|---|---|
| 1 | 建组、开账号、建共享目录 | `groupadd`、`useradd -m -G`、`chpasswd`、`chage -d 0`、`chmod 2770` | 第 5 章 |
| 2 | 安装软件 | `apt-get install -y nginx python3-venv` | 第 6 章 |
| 3 | 部署应用和 Python 环境 | `python3 -m venv`、`pip install -r requirements.txt` | 第 3、6 章 |
| 4 | 做成开机自启的服务 | `/etc/systemd/system/xinghuo.service`、`systemctl enable --now` | 第 7 章 |
| 5 | 配置 Nginx 反向代理 | `sites-available`、`ln -s`、`nginx -t`、`reload` | 第 9 章 |
| 6 | 防火墙只开 22 和 80 | `ufw allow OpenSSH`、`ufw allow 80/tcp`、`ufw enable` | 第 9 章 |
| 7 | 定时备份和巡检 | `backup.sh`、`check.sh`、`/etc/cron.d/` | 第 7、10 章 |
| 8 | 验证 | `curl http://127.0.0.1/health`、巡检脚本 | 第 9、10 章 |
| 9 | 安全登录（部署前手工完成） | `ssh-copy-id`、关闭密码登录 | 第 9 章 |

第 1～8 项全部写进一个部署脚本 `deploy.sh`（随书源码 `labs/ch10/deploy/deploy.sh`，约 140 行）。第 9 项涉及“别把自己锁在门外”，按 9.5.4 节手工完成更稳妥。

### 10.11.2 部署脚本的结构 { #10112 }

`deploy.sh` 用到的都是本章学过的语法，按清单分成 8 段。先看开头的设置和工具函数：

```bash
#!/bin/bash
# 星火 AI 应用一键部署脚本（第 10 章综合项目，实验 10-2）
# ……（用途和用法说明，略）
set -euo pipefail              # 出错就停、变量没定义就停、管道中任何一步失败都算失败

# ---------- 配置（按需修改） ----------
APP_USER=${SUDO_USER:-xiaoxu}          # 运行应用的用户：默认是执行 sudo 的人
GROUP=ai-team
MEMBERS="xiaoli xiaozhou xiaochen"
INIT_PASS='Xinghuo@2026'               # ← 改这里：组员的初始密码
SHARE_DIR=/srv/ai-team/data
APP_HOME=/home/$APP_USER/xinghuo
LABS=$(cd "$(dirname "$0")/../.." && pwd)   # 随书 labs 目录的位置

# ---------- 工具函数 ----------
step=0
log() {
    step=$((step + 1))
    echo
    echo "==== 第 $step 步：$1 ===="
}
ok() {
    echo "  [完成] $1"
}
skip() {
    echo "  [跳过] $1"
}
```

- `SUDO_USER` 是 `sudo` 自动设置的变量，值是“谁执行了 sudo”。`${SUDO_USER:-xiaoxu}` 在它为空时用 xiaoxu 代替。
- `$(dirname "$0")` 是脚本所在的目录，`/../..` 往上两层就是随书的 `labs` 目录，这样不管在哪个目录下运行，脚本都能找到 `app/`、`ch07/` 等文件。
- `log`、`ok`、`skip` 三个函数让每一步的输出格式整齐统一。

每一段都**先判断、再动手**，已经做过的就跳过，这样脚本可以放心地重复运行（这个性质叫“幂等”）。以第 1 段为例：

```bash
log "账号与共享目录"
if getent group "$GROUP" > /dev/null; then
    skip "组 $GROUP 已存在"
else
    groupadd "$GROUP"
    ok "建组 $GROUP"
fi
usermod -aG "$GROUP" "$APP_USER"
for u in $MEMBERS; do
    if id "$u" > /dev/null 2>&1; then
        skip "用户 $u 已存在"
    else
        useradd -m -s /bin/bash -G "$GROUP" "$u"
        echo "$u:$INIT_PASS" | chpasswd
        chage -d 0 "$u"
        ok "建用户 $u（首次登录要改密码）"
    fi
done
```

`getent group 组名` 查组是否存在，`id 用户名` 查用户是否存在，都用退出状态回答，正好给 `if` 用；`> /dev/null 2>&1` 把它们的输出丢掉。`echo "用户:密码" | chpasswd` 是在脚本里设置密码的标准方法（`passwd` 要交互输入，不适合脚本）。

其余各段的要点：

| 段 | 写法要点 |
|---|---|
| 2 安装软件 | `export DEBIAN_FRONTEND=noninteractive` 和 `apt-get install -y`：安装过程中不提问 |
| 3 应用 | `sudo -u "$APP_USER" 命令`：以普通用户身份建目录、建虚拟环境、装依赖，文件的主人不会变成 root |
| 4 服务 | `sed "s#/home/xiaoxu#/home/$APP_USER#g"` 把服务文件里的用户名换成实际用户，再写到 `/etc/systemd/system/` |
| 5 Nginx | `ln -sf` 建链接（已存在就覆盖），`nginx -t` 失败时 `set -e` 会让脚本停下 |
| 6 防火墙 | `ufw --force enable`：不再询问 y/n |
| 7 定时任务 | 把脚本装到 `/usr/local/bin/`，用 `cat > /etc/cron.d/xinghuo << CRON …… CRON` 写定时任务文件（`<<` 叫 Here Document，把两个 CRON 之间的多行内容作为输入） |
| 8 验证 | `curl -fs` 访问失败时输出“[失败]”并 `exit 1`；最后运行巡检脚本 |

完整的脚本请打开随书源码阅读，每段都有注释。读完试着回答：哪些步骤重复运行时会跳过？哪些会重新做一遍，为什么重新做也没关系？

### 10.11.3 在新服务器上一键部署 { #10113 }

在小许的电脑上：先按 9.5.2 节配好密钥登录，把随书的 `labs` 目录整个传上去，登录后运行部署脚本：

```text
xiaoxu@laptop:~$ ssh-copy-id xiaoxu@xinghuo-02
……
Number of key(s) added: 1
……
xiaoxu@laptop:~$ scp -r ~/labs xinghuo-02:~/ > /dev/null && echo 上传完成
上传完成
xiaoxu@laptop:~$ ssh xinghuo-02
……
xiaoxu@xinghuo-02:~$ cd ~/labs/ch10/deploy
xiaoxu@xinghuo-02:~/labs/ch10/deploy$ sudo bash deploy.sh
[sudo] password for xiaoxu:
开始部署：应用用户 xiaoxu，随书文件 /home/xiaoxu/labs

==== 第 1 步：账号与共享目录 ====
  [完成] 建组 ai-team
  [完成] 建用户 xiaoli（首次登录要改密码）
  [完成] 建用户 xiaozhou（首次登录要改密码）
  [完成] 建用户 xiaochen（首次登录要改密码）
  [完成] 共享目录 /srv/ai-team/data（2770，组 ai-team）

==== 第 2 步：安装 Nginx 和 Python 虚拟环境工具 ====
Scanning processes...
Scanning linux images...
  [完成] nginx 1.24.0 (Ubuntu)，Python 3.12.3

==== 第 3 步：部署应用和 Python 环境 ====
  [完成] 建虚拟环境 /home/xiaoxu/xinghuo/venv
  [完成] 安装依赖：flask==3.1.2 gunicorn==23.0.0

==== 第 4 步：把应用做成开机自启的服务 ====
  [完成] xinghuo 服务：active，开机自启：enabled

==== 第 5 步：配置 Nginx 反向代理 ====
  [完成] Nginx 配置检查通过并已重新加载

==== 第 6 步：防火墙只放行 SSH 和网页 ====
  [完成] Status: active，放行：OpenSSH 80/tcp

==== 第 7 步：设置定时备份和巡检 ====
  [完成] 每天 2:30 备份，每小时整点巡检（/etc/cron.d/xinghuo）

==== 第 8 步：验证 ====
  [完成] 通过 Nginx 访问应用：{"model":"v2","pid":2307,"status":"ok"}
===== 星火服务器巡检 2026-11-01 16:11:02 =====
[正常] 磁盘 / 已用 11%
[正常] 可用内存 1613 MB
[警告] 负载 2.08，CPU 只有 2 核
[正常] 服务 ssh 正在运行
[正常] 服务 nginx 正在运行
[正常] 服务 xinghuo 正在运行
巡检结果：发现 1 个问题，请处理！

部署完成！在浏览器中打开 http://10.0.2.15/ 试试。
```

从敲下命令到部署完成，编者的这台新服务器用了大约 8 分钟，大部分时间花在下载软件上，全程不用人插手。几点说明：

- `Scanning processes...`、`Scanning linux images...` 是 apt 装完软件后自动运行的 needrestart 检查（看看有没有服务需要重启），可以忽略；
- 巡检报了一个负载警告：刚刚装完软件、建完虚拟环境，这台 2 核的新服务器 1 分钟负载还在 2 以上，过几分钟就会降下来。这正说明巡检脚本在认真工作；
- 最后显示的 `10.0.2.15` 是服务器的内网地址（9.1.2 节），从外面访问用公网地址或名字。

再运行一次，看看“先判断、再动手”的效果（部分输出）：

```text
xiaoxu@xinghuo-02:~/labs/ch10/deploy$ sudo bash deploy.sh
开始部署：应用用户 xiaoxu，随书文件 /home/xiaoxu/labs

==== 第 1 步：账号与共享目录 ====
  [跳过] 组 ai-team 已存在
  [跳过] 用户 xiaoli 已存在
  [跳过] 用户 xiaozhou 已存在
  [跳过] 用户 xiaochen 已存在
  [完成] 共享目录 /srv/ai-team/data（2770，组 ai-team）
……
==== 第 3 步：部署应用和 Python 环境 ====
  [跳过] 虚拟环境已存在
  [完成] 安装依赖：flask==3.1.2 gunicorn==23.0.0
……
部署完成！在浏览器中打开 http://10.0.2.15/ 试试。
xiaoxu@xinghuo-02:~/labs/ch10/deploy$ cat /etc/cron.d/xinghuo
# 星火 AI 应用的定时任务（由 deploy.sh 生成）
30 2 * * * xiaoxu /usr/local/bin/xinghuo-backup >> /home/xiaoxu/xinghuo/logs/backup.log 2>&1
0 * * * * xiaoxu /usr/local/bin/xinghuo-check >> /home/xiaoxu/xinghuo/logs/check.log 2>&1
xiaoxu@xinghuo-02:~/labs/ch10/deploy$ ls -ld /srv/ai-team/data
drwxrws--- 2 root ai-team 4096 Nov  1 16:02 /srv/ai-team/data
xiaoxu@xinghuo-02:~/labs/ch10/deploy$ exit
```

已经存在的组、用户、虚拟环境都跳过了，其他步骤（复制配置、安装依赖）重新做一遍也不会出问题。`/etc/cron.d/` 下的文件比 `crontab -e` 多一个“用户名”字段（第 7 章 7.6 节）。最后在小许自己的电脑上验证：

```text
xiaoxu@laptop:~$ curl -s -X POST -H "Content-Type: application/json" -d '{"text":"电池不耐用，差评"}' http://xinghuo-02/api/predict
{"label":"negative","model":"v2","score":-2,"text":"电池不耐用，差评"}
```

新服务器上的情感分析应用把“电池不耐用，差评”判断为 `negative`（差评）。第二台服务器，只要再运行一遍同样的命令。

### 10.11.4 写上线文档 { #10114 }

服务器交付时，还要交一份**上线文档**，让接手的人知道这台服务器上有什么、怎么维护。小许参照附录 E 的模板写了一份，主要内容是：

1. **服务器信息**：主机名、内网和公网地址、系统版本、CPU 和内存、硬盘和挂载点；
2. **账号**：有哪些账号、属于哪些组、谁有 sudo；登录方式（仅密钥）；
3. **应用**：安装位置、虚拟环境、服务名、监听端口、Nginx 配置文件位置、日志位置；
4. **安全**：防火墙放行的端口、SSH 的设置；
5. **定时任务**：备份和巡检的时间、备份存放位置、保留几天；
6. **常用操作**：启动、停止、查看日志、恢复备份的命令；
7. **验证结果**：部署输出、浏览器访问、巡检结果的截图。

文档里的信息都可以用本书学过的命令查出来（`hostnamectl`、`ip -br addr`、`lsblk`、`df -h`、`getent group`、`sudo ss -tlnp`、`sudo ufw status`、`cat /etc/cron.d/xinghuo`），实验 10-2 要求你也交一份。

## 本章实验

!!! abstract "实验总览"
    | 实验 | 类型 | 建议时长 | 内容 |
    |---|---|---|---|
    | 实验 10-1 | ★ 必做 | 25 分钟 | 系统巡检脚本：运行、修改巡检脚本，制造异常验证报警，用 cron 每小时运行一次 |
    | 实验 10-2 | ★ 必做 | 课内 1 学时 + 课后 | 综合项目：读懂并运行一键部署脚本，在一台全新的 Ubuntu 上完成星火 AI 应用上线，提交脚本、截图和上线文档 |
    | 实验 10-3 | ☆ 选做 | 25 分钟 | 批量开账号：用 while read 从名单文件批量创建用户，并改进脚本 |

    实验文件在随书源码 `labs/ch10/`。运行结果是编者在 Ubuntu 24.04 虚拟机上实际运行得到的，时间、数值以你的环境为准。

### 实验 10-1 ★ 系统巡检脚本 { #10-1 }

**实验目的**

1. 能读懂一个完整的脚本，说出每一段的作用；
2. 会修改变量、增加检查项，会用 `bash -x` 观察执行过程；
3. 会用 cron 定时运行脚本并把结果记录到日志。

**实验环境**：Ubuntu 24.04（WSL 需按第 7 章开启 systemd）；第 7 章的 `xinghuo` 服务和第 6 章的 Nginx（没有的话，把脚本里的 `SERVICES` 改成 `"ssh cron"`）。

**实验数据**：随书源码 `labs/ch10/check.sh`。

**实验步骤**

第一档 · 跑通：

1. `mkdir -p ~/scripts`，把 `check.sh` 复制进去，`cd ~/scripts`，`bash check.sh`，再 `echo $?` 看退出状态。
2. 制造一个异常：`sudo systemctl stop nginx`（或 xinghuo），再运行，看警告和退出状态的变化；然后 `sudo systemctl start nginx` 恢复。
3. 用 vim 把 `DISK_LIMIT` 改成比你根分区当前使用率还小的数（比如 5），再运行，看磁盘警告；改回 80。
4. `bash -x check.sh 2>&1 | head -20`，找出 `use=` 和 `'[' … -ge 80 ']'` 两行，记录变量的实际值。
5. **定时运行。** `chmod +x check.sh`，`mkdir -p ~/xinghuo/logs`，先设成每分钟运行一次做测试：

    ```bash
    (crontab -l 2>/dev/null; echo "* * * * * $HOME/scripts/check.sh >> $HOME/xinghuo/logs/check.log 2>&1") | crontab -
    ```

    等两分钟后 `tail ~/xinghuo/logs/check.log`，确认有两次巡检的记录。然后 `crontab -e` 把时间改成 `0 * * * *`（每小时整点）。

第二档 · 改一改：

1. 增加一项检查：今天的备份文件 `/backup/data-$(date +%F).tar.gz` 是否存在，不存在时报警（参考 10.3.2 节的 `backup_check.sh`，别忘了 `warn=$((warn + 1))`）。
2. 增加一项检查：`/var/log/auth.log` 中 `Invalid user` 出现的次数超过 10 次时报警（提示：`count=$(sudo grep -c "Invalid user" /var/log/auth.log)`；cron 中运行时没有 sudo 密码，想一想怎么处理，或者只在手工运行时检查）。

第三档 · 挑战（选做）：改写脚本，让它只在发现问题时把那几行警告追加到 `~/xinghuo/logs/alert.log`，一切正常时什么都不写（提示：把输出先存进变量，或者在最后根据 `warn` 判断）。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 一切正常时的输出和退出状态 | |
| 停止服务后的警告和退出状态 | |
| `bash -x` 中 `use=` 的值、测试那一行的内容 | |
| `crontab -l` 的内容 | |
| check.log 中两次巡检的时间 | |
| 第二档增加的检查项代码 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `[: : integer expression expected` | 变量是空的，比如 `df` 的目录不存在，或命令写错了取不到数字 | `bash -x` 看变量的值，单独运行那条命令检查 |
| 服务明明在运行，却报“没有运行” | 服务名写错了（如 `sshd` 和 `ssh`） | `systemctl list-units --type=service` 查正确的名字 |
| check.log 里什么都没有 | cron 没运行、脚本没执行权限，或路径不是绝对路径 | `systemctl status cron`；`ls -l` 看权限；用 `$HOME` 或 `/home/用户名` 写完整路径 |
| WSL 中 `systemctl` 报 `System has not been booted with systemd` | WSL 没有开启 systemd | 按第 7 章“WSL 中的 systemd”开启后重启 WSL |

**思考与练习**

1. 巡检脚本为什么要用退出状态 0 和 1 表示结果？谁会用到它？
2. `${load%.*}` 把 `1.85` 变成了 `1`，这样判断会不会漏掉一些情况？你有更好的办法吗？

**实验报告要求**：提交修改后的 `check.sh`、记录表，附正常和异常两种情况的运行截图、`crontab -l` 和 `check.log` 的截图。

### 实验 10-2 ★ 综合项目：一键部署星火 AI 应用 { #10-2 }

**实验目的**

1. 读懂一个完整的部署脚本，把第 5～9 章的知识串起来；
2. 在一台全新的服务器上完成应用上线，学会验证部署结果；
3. 写出一份规范的上线文档。

**实验环境**：一台**全新**的 Ubuntu 24.04，三条路线任选：

- **虚拟机（推荐）**：新装一台，或者把第 1 章装好的虚拟机先拍快照，做完再恢复；
- **云服务器**：新开一台按量付费的，做完释放（安全组放行 22 和 80）；
- **WSL**：在现有的 Ubuntu 里运行也可以（脚本可以重复运行，已有的会跳过），需要先开启 systemd（第 7 章）；防火墙一步在 WSL 中效果不明显。

服务器能上网（要下载软件包和 Python 依赖，第 6 章换好国内镜像会快很多）。

**实验数据**：随书源码整个 `labs` 目录（`deploy.sh` 会用到 `labs/app`、`labs/ch07`、`labs/ch09`、`labs/ch10` 中的文件）。

**实验步骤**

第一档 · 跑通：

1. **读脚本。** 打开 `labs/ch10/deploy/deploy.sh`，对照 10.11 节回答：脚本分哪 8 步？哪些地方用到了 `if`、`for`、函数？`set -euo pipefail` 起什么作用？`INIT_PASS` 是什么？把答案写进实验报告。
2. **传上去。** 在自己的电脑上 `ssh-copy-id`，然后 `scp -r labs 用户@服务器:~/`（WSL 路线直接把 labs 复制到家目录）。
3. **部署。** 登录服务器，`cd ~/labs/ch10/deploy`，`sudo bash deploy.sh`，等待完成。如果中途出错停下，根据报错找原因（看是第几步），解决后重新运行。
4. **验证。** 在服务器上 `curl -s http://127.0.0.1/health`；在自己电脑的浏览器打开 `http://服务器地址/`（WSL 打开 `http://localhost/`），输入两句评论试试；`sudo ufw status`、`cat /etc/cron.d/xinghuo`、`getent group ai-team`、`ls -ld /srv/ai-team/data`。
5. **再运行一次**，看哪些步骤显示“跳过”。

第二档 · 改一改：

1. 把组员 `xiaowang` 加进 `MEMBERS`，重新运行，确认只新建了这一个用户。
2. 按 9.5.4 节关闭这台服务器的密码登录（保留一个窗口，另开窗口测试）。
3. **写上线文档**：按 10.11.4 节和附录 E 的模板，用命令查出每一项信息，写成一份文档。

第三档 · 挑战（选做）：给 `deploy.sh` 增加第 9 步：检查 `/etc/ssh/sshd_config` 和 `sshd_config.d/` 中的 `PasswordAuthentication`，如果还是 `yes`，**只输出提醒，不要自动修改**（想一想为什么不让脚本自动关闭密码登录）。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 服务器路线（虚拟机、云或 WSL）、主机名、IP | |
| 部署用时、是否一次成功（不成功写出报错和解决办法） | |
| 第二次运行时“跳过”的项目 | |
| 浏览器中两句评论的分析结果 | |
| `sudo ufw status` 放行的端口 | |
| 第二档新建 xiaowang 时的输出 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| `找不到 …/app/app.py，请在随书 labs/ch10/deploy 目录里运行本脚本` | 只传了 deploy.sh，没有传整个 labs 目录 | 把整个 labs 目录传上去，在 `labs/ch10/deploy` 里运行 |
| 第 2 步很久没反应 | 在下载软件包，网络慢 | 耐心等；先按第 6 章换国内镜像 |
| 第 3 步 pip 报错 `Could not find a version that satisfies the requirement` | 访问不到 PyPI | 按第 6 章 6.5.4 节给 pip 换国内镜像（`sudo -u 用户 pip config set …`），再运行 |
| 第 4 步后脚本停止，服务不是 active | 应用启动失败 | `sudo journalctl -u xinghuo -n 20` 看原因（第 7 章） |
| 第 8 步 `[失败] 通过 Nginx 访问不到应用` | 应用还没启动好，或 Nginx 配置有误 | 等几秒后 `curl http://127.0.0.1/health`；`sudo nginx -t` |
| 浏览器打不开，但服务器上 curl 正常 | 防火墙或云安全组没放行 80 | `sudo ufw status`；云控制台安全组 |

**思考与练习**

1. 如果第 5 步 `nginx -t` 失败，脚本会怎样？如果没有 `set -e` 又会怎样？
2. 为什么部署脚本把组员的初始密码写在脚本里是有风险的？你会怎样改进？

**实验报告要求**：提交（修改后的）`deploy.sh`、实验记录表、部署输出截图、浏览器访问截图、上线文档。这是全书的综合项目，可以占课程过程性考核的较大比重，具体由任课教师确定。

### 实验 10-3 ☆ 批量开账号 { #10-3 }

**实验目的**

1. 会用 `while read` 逐行读取文件，会用 `continue` 跳过不需要的行；
2. 会在脚本中检查参数和权限，使脚本可以安全地重复运行。

**实验环境**：Ubuntu 24.04（虚拟机或 WSL）。

**实验数据**：随书源码 `labs/ch10/add_users.sh`、`users.txt`。

**实验步骤**

第一档 · 跑通：

1. 读 `add_users.sh`，找出：检查是否用 root 运行的地方、检查参数的地方、跳过空行和注释的地方、判断用户是否已存在的地方。
2. 不加 sudo 运行一次，再 `sudo bash add_users.sh users.txt`，再运行一次。对照下面的结果：

    ```text
    xiaoxu@xinghuo:~/scripts$ bash add_users.sh users.txt
    请用 sudo 运行：sudo bash add_users.sh 名单文件
    xiaoxu@xinghuo:~/scripts$ sudo bash add_users.sh users.txt
    已创建：xiaoli
    已创建：xiaozhou
    已创建：xiaochen
    已创建：xiaowang
    完成：新建 4 个账号
    xiaoxu@xinghuo:~/scripts$ sudo bash add_users.sh users.txt
    跳过：xiaoli 已经存在
    跳过：xiaozhou 已经存在
    跳过：xiaochen 已经存在
    跳过：xiaowang 已经存在
    完成：新建 0 个账号
    xiaoxu@xinghuo:~/scripts$ getent group ai-team
    ai-team:x:1001:xiaoli,xiaozhou,xiaochen,xiaowang
    ```

3. `sudo chage -l xiaoli` 确认首次登录要改密码；`su - xiaoli` 用初始密码登录试试。

第二档 · 改一改：

1. 在 `users.txt` 里加两个名字，再运行，确认只创建新加的。
2. 改成每个用户一个随机密码：用 `pass=$(openssl rand -base64 9)` 生成，把“用户名 密码”追加到 `/root/new_users.txt`，并把这个文件的权限设为 600。

第三档 · 挑战（选做）：写一个 `del_users.sh`，读同一个名单删除这些用户（`userdel -r`）。删除前列出要删的用户并要求输入 `yes` 确认（提示：`read -p`）。做完后把实验中创建的用户都删掉。

**实验记录表**

| 项目 | 你的结果 |
|---|---|
| 四处检查分别在第几行 | |
| 三次运行的输出 | |
| `chage -l xiaoli` 中 Last password change 一行 | |
| 改为随机密码后 `/root/new_users.txt` 的权限 | |

**常见问题排查**

| 现象 | 原因 | 解决 |
|---|---|---|
| 最后一个用户没有被创建 | 名单文件最后一行没有换行符，`read` 读不到 | 用 vim 打开名单，在最后一行末尾按回车再保存 |
| `useradd: invalid user name` | 名字里有空格、大写字母或 Windows 换行符 | 检查名单；`sed -i 's/\r$//' users.txt` |
| `useradd: group 'ai-team' does not exist` | 组没有建 | 脚本里的 `groupadd` 一行被删了，或组名拼错 |

**思考与练习**

1. 为什么要先 `id "$name"` 判断用户是否存在？不判断会怎样？
2. 初始密码写在脚本里、所有人一样，有什么风险？`chage -d 0` 缓解了哪一部分？

**实验报告要求**：提交改进后的脚本、记录表和运行截图。实验结束后删除创建的测试用户。

## 本章小结

- **Shell 脚本**是写进文件、按顺序执行的命令。第一行 **Shebang** `#!/bin/bash`；运行方式：`bash 脚本`（不需要执行权限）、`./脚本`（需要 `chmod +x`）、`source 脚本`（在当前 Shell 执行，变量会保留）。
- **变量**：`名字=值`（等号两边不能有空格），`$名字` 或 `${名字}` 取值；`$(命令)` 命令替换，`$((算式))` 整数运算；单引号原样输出，双引号替换变量，使用变量习惯加双引号；`read -p` 读入输入。
- **位置参数** `$0`、`$1`……`$#`、`$@`；**退出状态** `$?`，0 成功、非 0 失败；`&&`、`||` 按退出状态决定是否执行；`exit 数字` 结束脚本。
- **条件测试** `[ ]`（两侧必须有空格）：文件 `-e -f -d -r -w -x -s`，数字 `-eq -ne -gt -ge -lt -le`，字符串 `= != -z -n`；`if … then … elif … else … fi`；`case … in 模式) … ;; esac`。
- **循环**：`for 变量 in 列表; do … done`（列表可以是词、通配符、`{1..3}`），`while 条件; do … done`，`while read -r 行; do … done < 文件`；`break` 跳出，`continue` 跳过本次。
- **函数** `名字() { … }`，函数里的 `$1` 是调用时的参数。`set -euo pipefail` 出错即停；`命令 || { 提示; exit 1; }`；脚本里的 `rm` 要格外小心。
- 调试：`bash -x` 看每一步的实际命令；CRLF 换行符用 `sed -i 's/\r$//'` 或 `dos2unix` 修正；`shellcheck` 检查写法。
- 读脚本：从上往下一段段问“在做什么”；网上的安装脚本先下载、再阅读、后运行。
- 巡检脚本用阈值变量、`warn` 计数和退出状态，配合 cron 每小时运行。AI 写的脚本要审查范围、空变量、失败处理、引号和演习，工具查不了意图。
- 综合项目：`deploy.sh` 按“账号 → 软件 → 应用 → 服务 → Nginx → 防火墙 → 定时任务 → 验证”8 步一键部署，每步先判断再动手，可以重复运行；最后写上线文档。

```mermaid
mindmap
  root((第 10 章<br/>Shell 脚本))
    基础
      Shebang
      bash ./ source
      注释与规范
    变量
      名字=值
      引号
      v1["$( ) 和 $(( ))"]
      read
      $1 $# $@
      $? 退出状态
    判断
      t1["[ ] 测试"]
      if elif else
      case
      && ||
    循环
      for
      while
      while read
      break continue
    函数与错误
      函数
      set -euo pipefail
      rm 要小心
    调试
      bash -x
      CRLF
      shellcheck
    实战
      巡检脚本 + cron
      审查 AI 脚本
      一键部署
      上线文档
```

**全书结语**

从第 1 章装好自己的 Ubuntu，到这一章用一个脚本在全新的服务器上完成部署，小许走完了一名 Linux 运维新人的完整成长路线：会用命令行，会管文件、用户和权限，会装软件、管服务、看硬盘和性能，会配网络、保安全，最后会用脚本把这一切自动化。

这些能力会在你后续的课程中反复用到：《大数据技术处理技术》要在 Linux 上搭集群，《云计算及应用》要用容器部署服务，《机器学习》《神经网络与深度学习》要在 GPU 服务器上训练模型。遇到不会的命令，记得第 2 章的 `man`、`--help` 和 `tldr`；遇到报错，先读报错信息，再查本书各章的“常见问题对照”和附录 C。祝你在 Linux 的世界里越走越远。

## 参考文献

正文中的上标编号（如<sup class="cite">[[1]](#ref10-1)</sup>）对应下面的文献。带链接的可以直接打开；书籍可在图书馆或电子书平台查阅。

<div class="refs" markdown>

**教材与专著**

- <span id="ref10-1"></span>[1] SHOTTS W. The Linux Command Line: A Complete Introduction[M]. 2nd ed. San Francisco: No Starch Press, 2019.
    <span class="ref-note">第四部分“编写 Shell 脚本”（第 24～36 章）从零讲到循环、函数和调试，与本章 10.1～10.6 节对应，例子很多。</span>
- <span id="ref10-2"></span>[2] 鸟哥. 鸟哥的 Linux 私房菜：基础学习篇[M]. 4 版. 北京: 人民邮电出版社, 2018.
    <span class="ref-note">第 12 章“学习 Shell 脚本”，中文讲解详细，适合课后复习。</span>

**官方文档与工具**

- <span id="ref10-3"></span>[3] Free Software Foundation. GNU Bash Reference Manual[EB/OL]. [2026-11-01]. <https://www.gnu.org/software/bash/manual/>.
    <span class="ref-note">bash 的官方手册，条件表达式、特殊参数（`$?`、`$#` 等）、`set` 选项以此为准。</span>
- <span id="ref10-4"></span>[4] HOLEN V. ShellCheck: a static analysis tool for shell scripts[EB/OL]. [2026-11-01]. <https://www.shellcheck.net/>.
    <span class="ref-note">可以在网页上直接粘贴脚本检查；wiki 中每个 SC 编号都有错误示例和改法，对应 10.6.3、10.10 节。</span>
- <span id="ref10-5"></span>[5] Google. Shell Style Guide[EB/OL]. [2026-11-01]. <https://google.github.io/styleguide/shellguide.html>.
    <span class="ref-note">大公司的 Shell 脚本编写规范，10.1.2 节“好脚本的样子”参考了其中的部分要求。</span>

</div>

## 课后练习

选择题和判断题可以直接点击选项作答，系统会马上告诉你对错，并展开答案与解析；多选题选好后点“提交答案”。简答和实操题请先自己作答，再点开“答案与解析”核对。每道题的解析下方都有“回看”链接，做错了可以直接跳回正文复习。

**一、单项选择题**

<div class="quiz" data-answer="B" markdown>

**1.** Shell 脚本第一行 `#!/bin/bash` 的作用是（　　）。

- A. 注释，没有任何作用
- B. 指定用 /bin/bash 解释执行这个脚本
- C. 给脚本加上执行权限
- D. 声明脚本的作者

</div>

??? tip "答案与解析"
    **答案：B**

    `#!` 开头的第一行叫 Shebang，用 `./脚本` 运行时，系统根据它找到解释器。它不能代替 `chmod +x`。

    考查：Shebang · 认知层次：记忆 · [回看 10.1.1](#1011)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**2.** 下列变量赋值语句中，正确的是（　　）。

- A. `name = xiaoxu`
- B. `$name=xiaoxu`
- C. `name=xiaoxu`
- D. `name =xiaoxu`

</div>

??? tip "答案与解析"
    **答案：C**

    赋值时等号两边不能有空格，变量名前不加 `$`；取值时才加 `$`。

    考查：变量定义 · 认知层次：记忆 · [回看 10.2.1](#1021)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**3.** 已知 `name=小许`，执行 `echo '你好，$name'` 的输出是（　　）。

- A. `你好，$name`
- B. `你好，小许`
- C. `你好，`
- D. 报错

</div>

??? tip "答案与解析"
    **答案：A**

    单引号里的内容原样输出，不替换变量；换成双引号才会输出“你好，小许”。

    考查：引号 · 认知层次：理解 · [回看 10.2.3](#1023)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**4.** 执行 `bash test.sh a "b c" d` 时，脚本中 `$#` 的值是（　　）。

- A. 1
- B. 2
- C. 4
- D. 3

</div>

??? tip "答案与解析"
    **答案：D**

    参数是 `a`、`b c`、`d` 三个，带引号的 `"b c"` 算一个参数。

    考查：位置参数 · 认知层次：应用 · [回看 10.2.5](#1025)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**5.** 判断变量 `n` 的值是否大于 10，正确的写法是（　　）。

- A. `[ $n > 10 ]`
- B. `[ "$n" -gt 10 ]`
- C. `["$n" -gt 10]`
- D. `[ "$n" -ge 10 ]`

</div>

??? tip "答案与解析"
    **答案：B**

    数字比较用 `-gt`（大于），`>` 在 Shell 中是重定向；方括号内侧必须有空格；`-ge` 是大于或等于。

    考查：数字比较 · 认知层次：应用 · [回看 10.3.1](#1031)
    { .quiz-meta }

<div class="quiz" data-answer="C" markdown>

**6.** 判断 `/backup` 是否存在并且是目录，应使用（　　）。

- A. `[ -f /backup ]`
- B. `[ -z /backup ]`
- C. `[ -d /backup ]`
- D. `[ -x /backup ]`

</div>

??? tip "答案与解析"
    **答案：C**

    `-d` 判断目录，`-f` 判断普通文件，`-z` 判断字符串为空，`-x` 判断可执行。

    考查：文件测试 · 认知层次：记忆 · [回看 10.3.1](#1031)
    { .quiz-meta }

<div class="quiz" data-answer="A" markdown>

**7.** 想看清脚本执行时每一步实际运行的命令和变量的值，应该用（　　）。

- A. `bash -x 脚本`
- B. `bash -n 脚本`
- C. `source 脚本`
- D. `chmod +x 脚本`

</div>

??? tip "答案与解析"
    **答案：A**

    `-x` 在执行每条命令前打印替换后的命令；`-n` 只检查语法、不执行（了解即可）。

    考查：调试 · 认知层次：应用 · [回看 10.6.1](#1061)
    { .quiz-meta }

<div class="quiz" data-answer="D" markdown>

**8.** 脚本开头加上 `set -e` 后，（　　）。

- A. 脚本会以 root 身份运行
- B. 每条命令执行前都要求确认
- C. 脚本中的变量都变成环境变量
- D. 任何一条命令失败，脚本就立即停止

</div>

??? tip "答案与解析"
    **答案：D**

    `set -e` 让脚本在命令失败时停止，防止“一步错、步步错”，比如 `cd` 失败后在错误的目录里删除文件。

    考查：错误处理 · 认知层次：理解 · [回看 10.5.2](#1052)
    { .quiz-meta }

<div class="quiz" data-answer="B" markdown>

**9.** 运行脚本时报 `$'\r': command not found`，最可能的原因是（　　）。

- A. 脚本没有执行权限
- B. 脚本是在 Windows 中编辑的，带有 CRLF 换行符
- C. 脚本的第一行写错了
- D. 变量没有定义

</div>

??? tip "答案与解析"
    **答案：B**

    Windows 的换行是 `\r\n`，多出的 `\r` 被 bash 当成命令。用 `sed -i 's/\r$//' 脚本` 或 `dos2unix` 转换。

    考查：CRLF · 认知层次：分析 · [回看 10.6.2](#1062)
    { .quiz-meta }

**二、多项选择题**

<div class="quiz quiz-multi" data-answer="ABD" markdown>

**10.** 关于运行脚本 `hello.sh`，下列说法正确的有（　　）。

- A. `bash hello.sh` 不需要脚本有执行权限
- B. `./hello.sh` 需要先 `chmod +x hello.sh`
- C. 当前目录下的脚本直接输入 `hello.sh` 就能运行
- D. `source hello.sh` 在当前 Shell 中执行，脚本中设置的变量执行完后仍然存在

</div>

??? tip "答案与解析"
    **答案：ABD**

    当前目录不在 `PATH` 中，直接输入 `hello.sh` 会报 `command not found`，要写成 `./hello.sh`。

    考查：运行方式 · 认知层次：理解 · [回看 10.1.1](#1011)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="ACD" markdown>

**11.** 下列关于退出状态的说法，正确的有（　　）。

- A. 退出状态为 0 表示命令执行成功
- B. `$?` 保存的是脚本的第一个参数
- C. `命令1 && 命令2` 只有命令 1 成功时才执行命令 2
- D. `if` 根据其后命令的退出状态决定执行哪个分支

</div>

??? tip "答案与解析"
    **答案：ACD**

    `$?` 是上一条命令的退出状态，第一个参数是 `$1`。

    考查：退出状态 · 认知层次：理解 · [回看 10.2.6](#1026)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="BCD" markdown>

**12.** 审查 AI 生成的删除文件的脚本时，应该重点检查（　　）。

- A. 脚本的行数是否足够多
- B. 删除的范围是否超出了需要
- C. 变量为空时会发生什么
- D. 某一步失败后脚本是否还会继续执行

</div>

??? tip "答案与解析"
    **答案：BCD**

    脚本的长短不说明好坏。还应检查变量是否加了引号、能否先预览再删除，并用 shellcheck 检查写法；工具查不了意图，范围要由人判断。

    考查：审查 AI 脚本 · 认知层次：评价 · [回看 10.10](#1010)
    { .quiz-meta }

<div class="quiz quiz-multi" data-answer="AC" markdown>

**13.** 一个部署脚本“可以安全地重复运行”，通常需要（　　）。

- A. 创建用户、组之前先判断是否已存在
- B. 每次运行前先重装操作系统
- C. 已经完成的步骤跳过，或者重复执行也不会产生副作用
- D. 去掉所有的错误检查

</div>

??? tip "答案与解析"
    **答案：AC**

    这叫“幂等”：`deploy.sh` 用 `getent group`、`id`、`[ -x … ]` 先判断，已做过的就跳过；复制配置、安装依赖这类步骤重复做也没有副作用。

    考查：部署脚本设计 · 认知层次：理解 · [回看 10.11.2](#10112)
    { .quiz-meta }

**三、判断题**

<div class="quiz quiz-judge" data-answer="×" markdown>

**14.** 在 `[ ]` 中比较两个字符串是否相等，应该使用 `-eq`。

</div>

??? tip "答案与解析"
    **答案：×**

    `-eq` 用于比较整数；字符串相等用 `=`，不相等用 `!=`。

    考查：字符串比较 · 认知层次：记忆 · [回看 10.3.1](#1031)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**15.** 在 `while` 循环中执行 `continue`，会跳过本次循环剩下的语句，直接开始下一次循环。

</div>

??? tip "答案与解析"
    **答案：√**

    `break` 是结束整个循环，`continue` 只跳过本次。

    考查：break 与 continue · 认知层次：理解 · [回看 10.4.3](#1043)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="×" markdown>

**16.** 在脚本中使用一个没有定义的变量，bash 默认会报错并停止执行。

</div>

??? tip "答案与解析"
    **答案：×**

    默认得到空值，不报错，这正是它危险的地方。加了 `set -u` 才会报错停止。

    考查：空变量 · 认知层次：理解 · [回看 10.2.1](#1021)
    { .quiz-meta }

<div class="quiz quiz-judge" data-answer="√" markdown>

**17.** shellcheck 能发现变量未加引号等写法问题，但不能判断脚本删除的范围是否符合你的本意。

</div>

??? tip "答案与解析"
    **答案：√**

    10.10 节中 shellcheck 没有发现 `find /` 删除整个系统临时文件的问题，因为它在语法上完全正确。

    考查：shellcheck · 认知层次：理解 · [回看 10.10](#1010)
    { .quiz-meta }

**四、简答题**

**18.** 写出下面脚本的输出（假设 `/etc` 存在，`/nodir` 不存在）：

```bash
#!/bin/bash
count=0
for d in /etc /nodir /tmp; do
    if [ -d "$d" ]; then
        echo "$d 是目录"
        count=$((count + 1))
    else
        echo "$d 不存在"
    fi
done
echo "共有 $count 个目录"
```

??? tip "答案与解析"
    **参考答案：**

    ```text
    /etc 是目录
    /nodir 不存在
    /tmp 是目录
    共有 2 个目录
    ```

    `for` 依次取出三个路径；`/etc`、`/tmp` 是目录，`count` 各加 1，最后为 2；`/nodir` 走 `else` 分支。可以用“脚本单步执行器”动画中的类似例子练习。

    考查：读脚本写输出 · 认知层次：应用 · [回看 10.4.1](#1041)
    { .quiz-meta }

**19.** 下面的脚本想“进入临时目录，清空里面的文件”，请指出至少三个问题，并写出改进后的脚本。

```bash
#!/bin/bash
dir=$1
cd $dir
rm -rf *
```

??? tip "答案与解析"
    **参考答案：** 问题：① 没给参数时 `dir` 为空，`cd` 回到家目录，`rm -rf *` 删掉家目录里的所有文件；② `cd` 失败（目录不存在、没权限）时脚本继续执行，在当前目录里删除；③ 变量没加引号，目录名有空格会出错；④ 没有任何预览或确认。改进：

    ```bash
    #!/bin/bash
    set -euo pipefail
    dir=${1:?用法：bash clean.sh 目录}
    if [ ! -d "$dir" ]; then
        echo "目录不存在：$dir"
        exit 1
    fi
    echo "将删除 $dir 下的这些文件："
    ls -A "$dir"
    read -p "确认删除请输入 yes：" answer
    [ "$answer" = "yes" ] || exit 0
    find "$dir" -mindepth 1 -delete
    ```

    考查：错误处理与安全 · 认知层次：评价 · [回看 10.5.2](#1052)
    { .quiz-meta }

**五、实操题**

**20.** 编写脚本 `svc_check.sh`：接受任意多个服务名作为参数（如 `bash svc_check.sh ssh nginx cron`），逐个检查是否在运行，输出“服务名：运行中”或“服务名：未运行”；没有给参数时输出用法并以状态 1 退出；最后输出未运行的服务个数，有未运行的服务时以状态 1 退出。

??? tip "答案与解析"
    **参考做法：**

    ```bash
    #!/bin/bash
    # 检查服务是否在运行。用法：bash svc_check.sh 服务名……
    if [ $# -eq 0 ]; then
        echo "用法：bash $0 服务名……"
        exit 1
    fi
    down=0
    for svc in "$@"; do
        if systemctl is-active --quiet "$svc"; then
            echo "$svc：运行中"
        else
            echo "$svc：未运行"
            down=$((down + 1))
        fi
    done
    echo "未运行的服务：$down 个"
    [ "$down" -eq 0 ]
    ```

    `$#` 判断参数个数，`"$@"` 依次取出每个参数（加双引号保持每个参数完整）；最后一行 `[ "$down" -eq 0 ]` 的退出状态就是脚本的退出状态：全部运行时为 0，否则为 1。测试：`bash svc_check.sh ssh nginx nosuchsvc; echo $?`。

    考查：综合编程 · 认知层次：创造 · [回看 10.8](#108)
    { .quiz-meta }
