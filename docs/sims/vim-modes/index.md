---
title: vim 模式切换
description: 在网页里用键盘操作一个仿真 vim，看普通、插入、命令行三种模式怎样切换，练习改配置文件、保存退出和“退不出 vim”（第 4 章）
---

# vim 模式切换

<iframe class="sim-frame" src="main.html" height="760" loading="lazy" title="vim 模式切换"></iframe>

[全屏打开](main.html){ target=_blank } · 对应教材：[4.1 文本编辑器](../../chapters/04-text/index.md#41)

## 教学说明

**学习目标**

1. 能说出 vim 三种模式的作用和切换按键（记忆）；
2. 能用 vim 修改配置文件并保存退出，遇到 E37 报错知道怎么处理（应用）。

**画面与操作**

- 黑色窗口是一个仿真的 vim，打开的是实验 4-1 的 `app.conf`；上方三个方框显示当前模式；
- 支持 i a A o O、Esc、h j k l 和方向键、0 $ gg G、x dd yy p u、/查找 n、:w :q :wq :q! :set nu :行号；
- 最下面一行与真实 vim 一致，显示 `-- INSERT --`、光标位置，以及 E37、E492 等报错；
- 右侧任务：改端口、改日志路径、保存退出，完成后打勾；退出后显示 grep 检查结果。

**课堂用法建议**

1. 先让学生故意改一个字再输入 `:q`，看到 E37 后讨论怎么办；
2. 手机上可以用下方的按键按钮操作；真实 vim 的练习见实验 4-1 和 `vimtutor`。
