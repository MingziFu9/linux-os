---
title: Linux 体系结构洋葱图
description: 点击硬件、内核、Shell、应用程序四层看各自的作用，一步步看 ls、python3 和输错的命令怎样在各层之间传递（第 1 章）
---

# Linux 体系结构洋葱图

<iframe class="sim-frame" src="main.html" height="520" loading="lazy" title="Linux 体系结构洋葱图"></iframe>

[全屏打开](main.html){ target=_blank } · 对应教材：[1.3 Linux 的体系结构](../../chapters/01-intro/index.md#13)

## 教学说明

**学习目标**

1. 能说出 Linux 四层结构及每层的作用（记忆、理解）；
2. 能描述一条命令从输入到显示结果经过了哪些层，并解释“command not found”为什么在 Shell 这一层就出现（理解）。

**画面与操作**

- 左边是四层同心圆，从外到内依次是应用程序、Shell、内核、硬件，点击任意一层，右边显示它的作用；
- 点“运行 ls”“运行 python3 hello.py”“输错命令 lss”，黄色圆点表示“请求”当前所在的层，按“下一步”或“自动播放”一步步推进，右边的终端在最后一步显示结果。

**数据来源**：步骤按 Linux 的实际工作过程简化而来（bash 查找 PATH、fork/execve 创建进程、系统调用读目录），终端输出与第 1、2 章的示例一致。

**课堂用法建议**

1. 先让学生说出“ls 是谁执行的”，再播放动画，纠正“Shell 直接读硬盘”之类的误解；
2. 播放“输错命令”，引出第 2 章的 PATH 和 command not found。
