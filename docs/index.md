# Linux 操作系统

**面向成人教育人工智能技术应用专业（专科）的《Linux 操作系统》教材**

<!-- 书名、课程信息框和“目录与实验”表由 python tools/course.py sync 根据 course.yml 生成；全书概览表由 python tools/book_stats.py 生成 -->

<!-- course:start -->
!!! abstract "课程信息"
    3 学分 · 54 学时（理论 48 学时 + 实验 6 学时） · 第 2 学期 · 10 章 · 30 个实验 · 期末闭卷

    对应证书：华为认证 openEuler 工程师（HCIA-openEuler）
<!-- course:end -->

<!-- showcase:start -->
## 先玩一玩

<p class="sc-tagline">不装虚拟机，在网页里敲下第一条 Linux 命令</p>

<div class="showcase" aria-label="精选交互动画">
<ol class="sc-list">
<li data-sim="sims/terminal/main.html" data-video="assets/showcase/terminal" data-title="网页模拟终端" data-play="40 多条常用命令，配好练习场景。"><img src="assets/showcase/terminal.jpg" alt="网页模拟终端截图" loading="lazy"><p class="sc-hook">打开网页就有一台 Linux，随便敲不怕弄坏</p><p><b>网页模拟终端</b>　40 多条常用命令，配好练习场景。</p><p><a href="sims/terminal/main.html">打开动画</a>　</p></li>
<li data-sim="sims/linux-layers/main.html" data-video="assets/showcase/linux-layers" data-title="Linux 体系结构洋葱图" data-play="点一层，看它负责什么。"><img src="assets/showcase/linux-layers.jpg" alt="Linux 体系结构洋葱图截图" loading="lazy"><p class="sc-hook">一条命令要穿过几层，才能到达硬件？</p><p><b>Linux 体系结构洋葱图</b>　点一层，看它负责什么。</p><p><a href="sims/linux-layers/main.html">打开动画</a>　<a class="sc-chap" href="chapters/01-intro/" title="第 1 章 认识 Linux 与搭建学习环境">去读第1章 →</a></p></li>
<li data-sim="sims/distro-tree/main.html" data-video="assets/showcase/distro-tree" data-title="发行版家族树" data-play="点一个发行版，看它的来历和包管理器。"><img src="assets/showcase/distro-tree.jpg" alt="发行版家族树截图" loading="lazy"><p class="sc-hook">Ubuntu、统信 UOS、麒麟是什么亲戚？</p><p><b>发行版家族树</b>　点一个发行版，看它的来历和包管理器。</p><p><a href="sims/distro-tree/main.html">打开动画</a>　<a class="sc-chap" href="chapters/01-intro/" title="第 1 章 认识 Linux 与搭建学习环境">去读第1章 →</a></p></li>
<li data-sim="sims/pipeline/main.html" data-video="assets/showcase/pipeline" data-title="管道流水线" data-play="每加一节管道，数据少一圈。"><img src="assets/showcase/pipeline.jpg" alt="管道流水线截图" loading="lazy"><p class="sc-hook">一行命令，从上万行日志里揪出访问最多的人</p><p><b>管道流水线</b>　每加一节管道，数据少一圈。</p><p><a href="sims/pipeline/main.html">打开动画</a>　<a class="sc-chap" href="chapters/04-text/" title="第 4 章 文本查看、编辑与处理">去读第4章 →</a></p></li>
<li data-sim="sims/perm-calc/main.html" data-video="assets/showcase/perm-calc" data-title="权限计算器" data-play="点格子，数字和字母同时变。"><img src="assets/showcase/perm-calc.jpg" alt="权限计算器截图" loading="lazy"><p class="sc-hook">rwxr-xr-x 和 755 到底是什么关系？</p><p><b>权限计算器</b>　点格子，数字和字母同时变。</p><p><a href="sims/perm-calc/main.html">打开动画</a>　<a class="sc-chap" href="chapters/05-users/" title="第 5 章 用户、组与权限">去读第5章 →</a></p></li>
</ol>
</div>
<!-- showcase:end -->

## 这本书讲什么

你用的网站、手机 App 背后的服务器，训练大模型的 GPU 集群，九成以上跑的是 Linux。做人工智能应用，代码写好以后，总要放到一台 Linux 服务器上去运行：登录服务器、装好环境、让程序在后台一直跑、出了问题看日志找原因。这门课教的就是这些本领。

全书跟着实习运维“小许”走完一个真实的任务：星火 AI 小组做了一个情感分析小应用，要部署到服务器 xinghuo 上给大家用。小许从装第一个 Ubuntu 开始，学命令行、管文件、改配置、开账号、装软件、管服务、看磁盘、配网络，最后写一个一键部署脚本，在一台全新的服务器上几分钟就把应用跑起来。

本书以 Ubuntu 24.04 LTS 为主线，首选在 Windows 上用 WSL2 学习，虚拟机和云服务器作为备选；每章用“openEuler 怎么做”小框介绍国产服务器操作系统 openEuler 的不同之处。不需要任何 Linux 基础，会用电脑打字就能开始。

## 本书的特点

- **通俗易懂**：用生活中的例子讲清原理，每条命令都给出完整示例和真实输出；
- **每章动手实验**：★ 为基础实验，☆ 为拓展实验，教师可按课时选做，其余作为课后练习；
- **结果真实**：书中的运行结果都是编者实际运行得到的；编写环境无法实际运行的部分标为“格式示意”或“以官方文档为准”；
- **在线练习**：每章课后的单选、多选和判断题可以在网页上直接作答，并查看解析；
- **贴近岗位与证书**：案例取自 AI 应用的部署和运维；附华为认证 openEuler 工程师（HCIA-openEuler）的[证书考点对照](certificate.md)。

## 全书概览

<!-- stats:start -->

| 章 | 正文字数 | 实验 | 课后练习<br>（可在线作答） | 术语 | 参考文献 | 交互动画 |
|---|---|---|---|---|---|---|
| [第 1 章](chapters/01-intro/index.md) | 0.9 万 | 3 | 20（17） | 18 | 9 | 2 |
| [第 2 章](chapters/02-command-line/index.md) | 0.8 万 | 3 | 20（17） | 17 | 7 | 1 |
| [第 3 章](chapters/03-files/index.md) | 0.7 万 | 3 | 20（17） | 8 | 6 | 2 |
| [第 4 章](chapters/04-text/index.md) | 0.6 万 | 3 | 20（17） | 9 | 7 | 2 |
| [第 5 章](chapters/05-users/index.md) | 0.7 万 | 3 | 20（17） | 8 | 6 | 2 |
| [第 6 章](chapters/06-packages/index.md) | 0.9 万 | 3 | 20（17） | 8 | 8 | 1 |
| [第 7 章](chapters/07-processes/index.md) | 0.8 万 | 3 | 20（17） | 8 | 7 | 2 |
| [第 8 章](chapters/08-storage/index.md) | 0.8 万 | 3 | 20（17） | 8 | 7 | 2 |
| [第 9 章](chapters/09-network/index.md) | 1.2 万 | 3 | 20（17） | 8 | 7 | 2 |
| [第 10 章](chapters/10-shell-script/index.md) | 0.9 万 | 3 | 20（17） | 8 | 5 | 1 |
| **合计** | **8.5 万** | **30** | **200（170）** | **100** | **69** | **17** |

正文字数只统计汉字，不含代码和课后练习；单选、多选和判断题可以在网页上直接作答。配套学习资源：[交互动画](sims/index.md) 17 个 · [学习图谱](learning-graph/index.md) 100 个概念 · [常见问题](faq/index.md) 25 问 · [术语表](appendix/glossary.md) 100 条。

<!-- stats:end -->

## 目录与实验

<!-- toc:start -->
| 章节 | 实验 |
|---|---|
| [第 1 章 认识 Linux 与搭建学习环境](chapters/01-intro/index.md) | 实验 1-1 ★ 用 WSL2 安装 Ubuntu 24.04<br>实验 1-2 ★ 认识我的系统：填写“系统身份证”<br>实验 1-3 ☆ 体验 openEuler，对比两个系统 |
| [第 2 章 命令行入门](chapters/02-command-line/index.md) | 实验 2-1 ★ 目录寻宝<br>实验 2-2 ★ 自己查帮助<br>实验 2-3 ☆ 打造顺手的命令行 |
| [第 3 章 文件与目录管理](chapters/03-files/index.md) | 实验 3-1 ★ 整理项目目录<br>实验 3-2 ★ 查找与打包<br>实验 3-3 ☆ 用软链接切换模型版本 |
| [第 4 章 文本查看、编辑与处理](chapters/04-text/index.md) | 实验 4-1 ★ 用 vim 改配置文件<br>实验 4-2 ★ 日志侦探<br>实验 4-3 ☆ 用 sed 批量改写配置文件 |
| [第 5 章 用户、组与权限](chapters/05-users/index.md) | 实验 5-1 ★ 给组员开账号<br>实验 5-2 ★ 共享目录与权限<br>实验 5-3 ☆ 权限故障排查 |
| [第 6 章 软件安装与包管理](chapters/06-packages/index.md) | 实验 6-1 ★ 换源并安装工具<br>实验 6-2 ★ 为 AI 应用准备 Python 环境<br>实验 6-3 ☆ openEuler 上的 dnf 与 iSula |
| [第 7 章 进程、服务与定时任务](chapters/07-processes/index.md) | 实验 7-1 ★ 管住进程<br>实验 7-2 ★ 让 AI 应用开机自启<br>实验 7-3 ☆ 每天自动备份 |
| [第 8 章 磁盘、文件系统与系统监控](chapters/08-storage/index.md) | 实验 8-1 ★ 磁盘侦探<br>实验 8-2 ★ 挂载一块新磁盘<br>实验 8-3 ☆ 找出变慢的原因 |
| [第 9 章 网络配置与远程管理](chapters/09-network/index.md) | 实验 9-1 ★ 配网络、查端口<br>实验 9-2 ★ 安全的远程登录<br>实验 9-3 ☆ 用 Nginx 发布 AI 应用 |
| [第 10 章 Shell 脚本编程与综合项目](chapters/10-shell-script/index.md) | 实验 10-1 ★ 系统巡检脚本<br>实验 10-2 ★ 综合项目：一键部署星火 AI 应用<br>实验 10-3 ☆ 批量开账号 |

附录：[A 常用命令速查](appendix/a-commands.md) · [B 实验环境与随书文件](appendix/b-environment.md) · [C 常见报错速查](appendix/c-errors.md) · [D 术语表](appendix/glossary.md) · [E 实验报告模板与综合项目指南](appendix/e-project.md) · [F openEuler 命令速查](appendix/f-openeuler.md)
<!-- toc:end -->

## 配套资源

- [交互动画](sims/index.md)、[学习图谱](learning-graph/index.md)、[常见问题](faq/index.md)
- 实验代码与数据：仓库中的 `labs/` 目录
- 课件、教案和 Word/PDF 版教材：见仓库的 Releases 页面
