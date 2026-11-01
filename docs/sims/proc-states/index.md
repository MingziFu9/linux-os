---
title: 进程状态与信号
description: 用模拟训练脚本体验前台、后台、暂停和结束四种状态，比较 Ctrl+C、kill、kill -9、关闭终端和 nohup 的效果（第 7 章）
---

# 进程状态与信号

<iframe class="sim-frame" src="main.html" height="640" loading="lazy" title="进程状态与信号"></iframe>

[全屏打开](main.html){ target=_blank } · 对应教材：[7.3 前台与后台](../../chapters/07-processes/index.md#73)

## 教学说明

**学习目标**

1. 能说出前台运行、后台运行、暂停、结束四种状态，以及 `&`、Ctrl+Z、`bg`、`fg` 怎样在它们之间切换（理解）；
2. 能比较 Ctrl+C、`kill`、`kill -9`、关闭终端发出的信号和对程序的影响，会用 `nohup` 让任务在退出后继续运行（应用）。

**画面与操作**

- 上方按钮只在当前状态下能用时才亮；左边状态图高亮当前状态，橙色箭头是刚才走过的路径；
- 右边终端里的提示（`[1] 4448`、`Stopped`、`Done`、`Killed` 等）和 `train_sim.py` 的输出，与编者在 Ubuntu 24.04 上实测一致，PID 是示意；
- 下方表格显示 PID、ps 中的 STAT、已训练轮数和检查点，可以看出 `kill` 会保存检查点，`kill -9` 和关闭终端不会。

**课堂用法建议**

1. 先让学生预测：后台运行时关闭终端，训练还在继续吗？再分别用“后台启动”和“nohup 后台启动”验证；
2. 对比 `kill` 和 `kill -9` 后“检查点”一栏的不同，讨论为什么应该先用 `kill`；
3. 最后让学生在自己的 Ubuntu 里照 7.3 节用 `train_sim.py` 实际操作一遍。
