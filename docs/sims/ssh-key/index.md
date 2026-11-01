---
title: SSH 密钥登录
description: 一步步看 ssh-keygen、ssh-copy-id 和密钥登录时电脑与服务器交换了什么，体验“没有公钥”和“指纹变了”两种失败情况（第 9 章）
---

# SSH 密钥登录

<iframe class="sim-frame" src="main.html" height="720" loading="lazy" title="SSH 密钥登录"></iframe>

[全屏打开](main.html){ target=_blank } · 对应教材：[9.5.2 密钥登录](../../chapters/09-network/index.md#952)

## 教学说明

**学习目标**

1. 能说出公钥、私钥、`authorized_keys`、`known_hosts` 各自保存在哪里、起什么作用（理解）；
2. 能解释密钥登录为什么比密码安全：私钥从不在网络上传输（理解）；
3. 能根据 `Permission denied (publickey)` 和 `REMOTE HOST IDENTIFICATION HAS CHANGED` 判断原因（分析）。

**画面与操作**

- 左边是小许的电脑，右边是服务器 xinghuo；当前步骤用到的文件高亮为蓝色，出问题的标为红色；
- 中间的黄色小卡片是这一步在网络上传递的内容；
- 四个场景：① 准备钥匙（`ssh-keygen`、`ssh-copy-id`）；② 密钥登录的握手过程；③ 服务器上没有你的公钥；④ 服务器指纹变了；
- 下方终端里的文字来自编者在 Ubuntu 24.04 上的实测。

**课堂用法建议**

1. 先用“锁和钥匙”的比喻提问：锁（公钥）丢了要紧吗？钥匙（私钥）丢了呢？再看场景 ②，让学生找出私钥有没有离开电脑；
2. 场景 ③ 后讨论：换了一台新电脑，该怎样重新登录服务器？
3. 场景 ④ 后讨论：什么情况下可以放心删除 known_hosts 里的旧记录，什么情况下要先报告管理员。
