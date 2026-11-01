# 第 10 章 Shell 脚本编程与综合项目：实验代码与数据

| 文件 | 用途 |
|---|---|
| `hello.sh` | 10.1 节：第一个脚本 |
| `args.sh` | 10.2.5 节：位置参数 |
| `greet.sh` | 10.2.4 节：read 读入输入 |
| `backup_check.sh` | 10.3.2 节：if 判断今天的备份是否完成 |
| `disk_level.sh` | 10.3.2 节：if/elif 判断磁盘使用率等级 |
| `app.sh` | 10.3.3 节：case 管理应用服务 |
| `cleanup.sh` | 10.5.2 节：cd 失败的危险与 set -e |
| `check.sh` | 10.8 节、实验 10-1：系统巡检脚本 |
| `ai_clean.sh` | 10.10 节：AI 生成的有风险的脚本（只用于审查，不要运行） |
| `clean_safe.sh` | 10.10 节：审查修改后的安全版本 |
| `add_users.sh`、`users.txt` | 实验 10-3：批量开账号 |
| `deploy/deploy.sh` | 10.11 节、实验 10-2：一键部署星火 AI 应用（需要整个 labs 目录） |

一键部署：把整个 `labs` 目录传到一台全新的 Ubuntu 24.04 上，然后

```bash
cd labs/ch10/deploy
sudo bash deploy.sh
```
