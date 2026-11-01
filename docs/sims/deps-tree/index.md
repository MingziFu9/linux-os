---
title: 依赖关系树
description: 用 apt 装上 tree、htop、nginx、python3-venv，看自动拉来哪些依赖；卸载后哪些包变成“没人用”，再用 autoremove 清理（第 6 章）
---

# 依赖关系树

<iframe class="sim-frame" src="main.html" height="900" loading="lazy" title="依赖关系树"></iframe>

[全屏打开](main.html){ target=_blank } · 对应教材：[6.3 用 apt 管理软件](../../chapters/06-packages/index.md#63)

## 教学说明

**学习目标**

1. 能解释什么是软件包的依赖，以及 apt 为什么会“多装”几个包（理解）；
2. 能区分手动安装和自动安装的包，说出 `apt remove` 与 `apt autoremove` 的分工（应用）。

**画面与操作**

- 上方四个软件都可以“装”和“卸”；左边画出刚才那个软件的依赖关系树，绿色是这次新装的，灰色是系统本来就有的；
- 卸载后，当初跟着装进来、现在已经没有任何包需要的依赖变成橙色，点 `sudo apt autoremove` 才会被清理；
- 右边列出本机装了的包，标出“手动”“自动”“系统”；
- 终端里的提示、下载量、占用空间和释放空间都是编者在 Ubuntu 24.04 上逐个实测的数字（为了简洁，省略了下载进度和版本号）。

**数据来源**：依赖关系来自 `apt-cache depends`，数字来自 2026 年 11 月在 Ubuntu 24.04.5 上实际执行 `apt install`、`apt remove`、`apt autoremove` 的输出。系统里已有哪些库会因电脑而异。

**课堂用法建议**

1. 装 htop 之前，先让学生运行 `apt-cache depends htop`，预测 apt 会多装哪几个包，再点“装”验证；
2. 先装 htop 和 nginx，再卸 htop，问学生：autoremove 会不会把 libc6 也删掉？为什么？
3. 最后让学生在自己的 Ubuntu 里照 6.3.4 节做一遍 `remove` 和 `autoremove`，对照动画里的提示。
