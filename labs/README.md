# 随书文件

《Linux 操作系统》各章实验用到的脚本、配置文件和示例应用，按章存放。所有文件都在 Ubuntu 24.04 LTS 上实际运行过。使用方法见教材[附录 B](https://mingzifu9.github.io/linux-os/appendix/b-environment/)。

把整个目录复制到自己的 Ubuntu 里：

```bash
git clone https://github.com/MingziFu9/linux-os.git
cd linux-os/labs
```

不会用 git 的，可以在仓库页面点 Code → Download ZIP，下载后用 `unzip` 解压。

| 位置 | 内容 | 使用章节 |
|---|---|---|
| `ch02/make_treasure.sh` | 生成“目录寻宝”用的目录和文件 | 实验 2-1 |
| `ch03/make_messy.sh` | 在家目录生成 15 个乱放的文件 | 第 3 章、实验 3-1 |
| `ch04/access.log` | Nginx 访问日志样例（由 `gen_access_log.js` 按固定种子生成，内容为虚构） | 第 4 章、实验 4-2 |
| `ch04/app.conf`、`ch04/conf/` | 用 vim、sed 修改的配置文件 | 实验 4-1、4-3 |
| `ch04/train.log` | 训练日志样例 | 第 4 章 |
| `app/` | 星火评论情感分析小应用（Flask + gunicorn），以及模拟训练脚本 `train_sim.py`、捣乱脚本 `hog.sh` | 第 6～10 章 |
| `ch07/xinghuo.service`、`ch07/backup.sh` | systemd 单元文件、备份脚本 | 第 7 章、实验 7-2、7-3 |
| `ch08/make_bloat.sh` | 制造“磁盘被塞满”的现场（约 1.3 GB，做完请清理） | 实验 8-1 |
| `ch09/50-static.yaml`、`ch09/xinghuo.nginx` | netplan 固定 IP 配置、Nginx 站点配置 | 第 9 章、实验 9-1、9-3 |
| `ch10/` | 第 10 章的全部脚本，`deploy/deploy.sh` 是综合项目的一键部署脚本，详见 `ch10/README.md` | 第 10 章 |

书中的人物（小许、老马、方组长等）、主机名 xinghuo 和日志里的数据均为教材编写虚构；`203.0.113.x` 是专门留给文档示例用的地址。
