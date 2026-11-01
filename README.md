# Linux 操作系统（网络教材）

面向成人教育人工智能技术应用专业（专科）的《Linux 操作系统》网络教材，课程代码 53362，3 学分 54 学时（线上理论 38 + 线上实验 6 + 线下理论 10），第 2 学期，期末闭卷。以 Ubuntu 24.04 LTS 为主线，首选 WSL2 学习环境，每章对照 openEuler 24.03 LTS，附华为认证 openEuler 工程师（HCIA-openEuler）考点对照。

网页版：<https://mingzifu9.github.io/linux-os/>

## 内容

跟着实习运维“小许”，把“星火 AI 小组”的情感分析应用一步步部署到服务器上：

| 章 | 标题 |
|---|---|
| 1 | 认识 Linux 与搭建学习环境 |
| 2 | 命令行入门 |
| 3 | 文件与目录管理 |
| 4 | 文本查看、编辑与处理 |
| 5 | 用户、组与权限 |
| 6 | 软件安装与包管理（含 Python 虚拟环境、iSula） |
| 7 | 进程、服务与定时任务 |
| 8 | 磁盘、文件系统与系统监控（含 LVM） |
| 9 | 网络配置与远程管理（SSH、ufw、Nginx） |
| 10 | Shell 脚本编程与综合项目（一键部署） |

每章含学习目标、情景导入、正文、“openEuler 怎么做”对照框、考点框、AI 与 Linux、3 个实验（2 个基础 ★、1 个拓展 ☆）、小结、20 道课后练习（单选、多选、判断可在线作答）和参考文献。另有 18 个交互动画（含网页模拟终端）、附录 A～F（命令速查、实验环境、报错速查、术语表、实验报告模板与综合项目指南、openEuler 命令速查）、两套闭卷在线模拟卷、常见问题、学习图谱和证书考点对照。

## 目录结构

| 路径 | 内容 |
|---|---|
| `course.yml` | 课程配置：书名、学时、章节、附录。改完运行 `python tools/course.py sync` |
| `docs/chapters/` | 10 章正文 |
| `docs/sims/` | 交互动画（每个文件夹一个，`common/` 是公共样式和脚本，`terminal/` 是网页模拟终端） |
| `docs/appendix/` | 附录 A～F |
| `docs/learning-graph/` | 学习图谱（由 `tools/build_graph.py` 根据术语表和先修关系生成） |
| `docs/faq/`、`docs/mock-exam.md`、`docs/certificate.md` | 常见问题、在线模拟卷、证书考点对照 |
| `labs/` | 实验脚本、配置文件和示例应用，见 `labs/README.md` |
| `slides/`、`lesson-plans/` | 每章课件底稿（`chNN.md`）和教案底稿（`chNN.yml`） |
| `tools/` | 维护脚本 |
| `.github/workflows/pages.yml` | 推送到 `main` 后自动发布网页 |
| `.github/workflows/exports.yml` | 手动运行，在 GitHub 上生成课件、教案和 Word/PDF 版 |

## 本地预览

```bash
pip install -r requirements-docs.txt
mkdocs serve          # 浏览器打开 http://127.0.0.1:8000
mkdocs build --strict # 提交前确认没有警告
```

## 维护脚本

```bash
python tools/course.py sync                # 按 course.yml 更新导航、首页、章节骨架等
python tools/glossary_links.py anchors     # 给术语表每个术语加锚点
python tools/glossary_links.py link 03     # 第 3 章正文中的术语改成悬停可见定义的链接
python tools/glossary_links.py concepts 03 # 生成第 3 章的“本章概念清单”
python tools/build_graph.py                # 由术语表生成学习图谱数据
python tools/graph_text.py                 # 检查学习图谱并生成文字版
python tools/book_stats.py                 # 更新首页“全书概览”统计表
python tools/make_mock_exam.py             # 从各章课后练习重新组两套模拟卷
```

## 课件、教案和 Word/PDF 版

```bash
pip install -r requirements-tools.txt
npm install && npx playwright install chromium
npm run figures                            # 把 Mermaid 图和交互动画渲染成图片

python tools/make_slides.py build all      # → build/课件/第NN章 章名.pptx
python tools/make_lesson_plan.py build all # → build/教案/第NN章 章名 教案.docx
python tools/export_docx.py --pdf          # → build/Linux 操作系统.docx 和 .pdf（需要 pandoc 和 LibreOffice）
```

本机不想装这些工具时，在 GitHub 仓库的 **Actions → 导出课件、教案和 Word/PDF → Run workflow** 运行一次，在运行页面底部的 Artifacts 下载。

## 关于运行结果

- 书中命令的输出是编者在 Ubuntu 24.04.5 LTS（内核 6.8）虚拟机上实际运行得到的；第 9 章的远程登录、防火墙用另一台主机扮演“学生电脑”实测，第 10 章的一键部署在一台全新安装的服务器上实测。实测环境见附录 B.7。
- 第 9 章的 `203.0.113.x` 是专门留给文档示例的地址段（RFC 5737）。
- 编写环境做不到的内容标为“格式示意”或“以官方文档为准”：Windows 上的 WSL 安装界面、openEuler 的 `nmcli` 和 `firewall-cmd`、iSula，以及第 8 章 8.8 节 `nvidia-smi` 的输出（编者环境没有 GPU，按学校 A40 服务器的配置整理）。
- 书中人物、主机名和日志数据均为教材编写虚构。
