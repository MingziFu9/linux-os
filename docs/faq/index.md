---
title: 常见问题
description: 按类别整理的常见问题，每个答案都链接回教材正文
---

# 常见问题

这里按类别整理了学习本课程时最常遇到的问题。点开问题查看简短的回答，想深入了解，就顺着链接回到正文对应的小节。命令报错的速查表见[附录 C 常见报错速查](../appendix/c-errors.md)。

## 课程与学习方法 { #faq-1 }

??? question "我只用过 Windows，学 Linux 难不难？"

    不难。本书从零开始，每条命令都给完整的示例和正常输出。关键是每天敲一敲：先在[网页模拟终端](../sims/terminal/index.md)里练，再在自己的 Ubuntu 上做一遍。详见[第 1 章](../chapters/01-intro/index.md)。

??? question "要不要背命令？"

    常用的二三十条命令用多了自然就记住了，不用死记硬背。记不住选项时会查帮助更重要（`--help`、`man`、`tldr`），见[第 2 章](../chapters/02-command-line/index.md)。闭卷考试的重点在每章的“考点”框里。

??? question "学 Ubuntu 还是 openEuler？考 HCIA-openEuler 怎么办？"

    本书以 Ubuntu 24.04 为主线，每章用“openEuler 怎么做”小框说明不同之处，大部分命令两者完全一样。想考 HCIA-openEuler 的同学，建议再装一个 openEuler，把小框里的命令都敲一遍，并对照[证书考点对照](../certificate.md)和[附录 F](../appendix/f-openeuler.md)复习。

## 实验环境与排错 { #faq-2 }

??? question "我的电脑装不了 WSL2 怎么办？"

    可以用 VirtualBox 虚拟机装 Ubuntu（[附录 B](../appendix/b-environment.md) 有图解），也可以领一台云服务器的免费试用。实在不行，先用[网页模拟终端](../sims/terminal/index.md)完成第 2～5 章的练习。

??? question "设置密码时屏幕上什么都不显示，是不是键盘坏了？"

    不是。Linux 输入密码时不显示任何字符，连星号都没有，这是为了防止旁边的人看到密码长度。照常输入、按回车即可。见[实验 1-1](../chapters/01-intro/index.md#1-1)。

??? question "书上的输出和我的电脑不一样？"

    用户名、主机名、时间、内核版本号、文件大小这些因电脑而异，以你的为准；命令的格式和关键内容应该一样。书中注明“格式示意”的，是编者环境无法完全复现的界面（如 Windows 的安装提示）。
