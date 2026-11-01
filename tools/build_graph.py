"""由术语表和本文件里的先修关系生成学习图谱 data.js。

用法：python tools/build_graph.py && python tools/graph_text.py
节点 = 术语表全部术语（章号取自术语表的章节小节）；类别和先修关系在下面的 CATS、PRE 中手工整理。
新增术语后，在 CATS 中给它归类、在 PRE 中写它的直接先修，再运行本脚本。
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from glossary_links import anchor_id  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
GLOSSARY = DOCS / "appendix/glossary.md"

CATS = {
    "系统与环境": "操作系统 开源 Unix GNU_计划 GPL 内核 系统调用 发行版 openEuler LTS WSL 虚拟机 快照 云服务器",
    "命令行基础": "Shell 终端 命令提示符 root 命令行 bash 选项 参数 内置命令 man_手册 Tab_补全 命令历史 别名 环境变量 PATH",
    "文件与文本": "根目录 家目录 工作目录 绝对路径 相对路径 隐藏文件 FHS 一切皆文件 通配符 inode 硬链接 软链接 打包 压缩 "
                "vim 标准输入 标准输出 标准错误 重定向 管道 正则表达式 sed awk",
    "用户与软件": "UID 用户组 主组 附加组 sudo 文件权限 umask 特殊权限 软件包 依赖 软件源 镜像站 APT DNF 虚拟环境 容器",
    "进程与存储": "进程 PID 作业 信号 服务 systemd 单元文件 cron 分区 文件系统 挂载 fstab LVM 平均负载 交换空间 日志轮转",
    "网络与安全": "IP_地址 网关 DNS 端口 SSH 密钥对 防火墙 反向代理",
    "Shell 脚本": "Shell_脚本 Shebang 变量 位置参数 退出状态 条件测试 循环 函数",
}

PRE = {  # 概念: 直接先修（空格分隔，术语名中的空格写成下划线）
    # 第 1 章
    "操作系统": "", "开源": "", "Unix": "操作系统", "GNU_计划": "Unix 开源", "GPL": "开源", "内核": "操作系统",
    "Shell": "内核", "系统调用": "内核", "发行版": "内核 GNU_计划", "openEuler": "发行版", "LTS": "发行版", "WSL": "发行版",
    "虚拟机": "操作系统", "快照": "虚拟机", "云服务器": "虚拟机",
    # 第 2 章
    "终端": "Shell", "命令提示符": "终端", "root": "命令提示符", "命令行": "终端", "bash": "Shell", "选项": "命令行",
    "参数": "命令行", "内置命令": "bash", "man_手册": "选项", "根目录": "命令行", "家目录": "根目录", "工作目录": "根目录",
    "绝对路径": "根目录", "相对路径": "工作目录", "隐藏文件": "家目录", "Tab_补全": "命令行", "命令历史": "bash",
    "别名": "bash", "环境变量": "bash", "PATH": "环境变量",
    # 第 3 章
    "FHS": "根目录", "一切皆文件": "FHS", "通配符": "相对路径", "inode": "一切皆文件", "硬链接": "inode",
    "软链接": "硬链接 绝对路径", "打包": "通配符", "压缩": "打包",
    # 第 4 章
    "vim": "命令行", "标准输入": "命令行", "标准输出": "命令行", "标准错误": "标准输出", "重定向": "标准输出 标准错误",
    "管道": "标准输入 标准输出", "正则表达式": "通配符", "sed": "正则表达式", "awk": "管道",
    # 第 5 章
    "UID": "root", "用户组": "UID", "主组": "用户组", "附加组": "用户组", "sudo": "root 附加组", "文件权限": "用户组",
    "umask": "文件权限", "特殊权限": "文件权限",
    # 第 6 章
    "软件包": "发行版", "依赖": "软件包", "软件源": "软件包", "镜像站": "软件源", "APT": "依赖 软件源 sudo",
    "DNF": "APT openEuler", "虚拟环境": "APT", "容器": "虚拟环境 内核",
    # 第 7 章
    "进程": "内核", "PID": "进程", "作业": "进程", "信号": "PID", "服务": "进程", "systemd": "服务", "单元文件": "systemd",
    "cron": "服务",
    # 第 8 章
    "分区": "一切皆文件", "文件系统": "分区", "挂载": "文件系统 根目录", "fstab": "挂载", "LVM": "分区", "平均负载": "进程",
    "交换空间": "分区", "日志轮转": "cron",
    # 第 9 章
    "IP_地址": "", "网关": "IP_地址", "DNS": "IP_地址", "端口": "IP_地址 进程", "SSH": "端口 服务", "密钥对": "SSH",
    "防火墙": "端口", "反向代理": "端口 服务",
    # 第 10 章
    "Shell_脚本": "bash", "Shebang": "Shell_脚本", "变量": "Shell_脚本 环境变量", "位置参数": "变量 参数",
    "退出状态": "Shell_脚本", "条件测试": "退出状态 变量", "循环": "条件测试", "函数": "位置参数",
}


def main():
    text = GLOSSARY.read_text(encoding="utf-8")
    nodes, chapters, chdirs = [], [""], [""]
    yml = (ROOT / "course.yml").read_text(encoding="utf-8")
    for d, short in re.findall(r"\{dir: (\S+), title: [^,]+, short: ([^,]+),", yml):
        chdirs.append(d)
        chapters.append(short.strip())
    cat_of = {t.replace("_", " "): i for i, ts in enumerate(CATS.values()) for t in ts.split()}
    for sec in re.split(r"\n## ", text)[1:]:
        m = re.match(r"第 (\d+) 章", sec)
        if not m:
            continue
        ch = int(m.group(1))
        for name, en, defi in re.findall(r'\| <span id="g-[^"]+"></span>([^|]*?) \| ([^|]*) \| ([^|]*) \|', sec):
            if name not in cat_of:
                raise SystemExit(f"术语“{name}”没有在 CATS 中归类")
            nodes.append({"id": name, "ch": ch, "cat": cat_of[name], "a": anchor_id(name), "d": defi.strip()})
    ids = {n["id"] for n in nodes}
    edges = []
    for n in nodes:
        key = n["id"].replace(" ", "_")
        if key not in PRE:
            raise SystemExit(f"术语“{n['id']}”没有在 PRE 中写先修")
        for p in PRE[key].split():
            p = p.replace("_", " ")
            if p not in ids:
                raise SystemExit(f"“{n['id']}”的先修“{p}”不在术语表里")
            edges.append([p, n["id"]])
    out = ["// 学习图谱数据：由 tools/build_graph.py 根据附录术语表和先修关系生成，请勿手改",
           "// 改完后运行 python tools/graph_text.py，检查数据并更新 index.md 里的文字版",
           "var CATS = " + json.dumps(list(CATS), ensure_ascii=False) + ";",
           "var CHAPTERS = " + json.dumps(chapters, ensure_ascii=False) + ";",
           "var CHDIRS = " + json.dumps(chdirs, ensure_ascii=False) + ";",
           "var NODES = [\n" + ",\n".join("  " + json.dumps(n, ensure_ascii=False) for n in nodes) + "\n];",
           "var EDGES = " + json.dumps(edges, ensure_ascii=False) + ";", ""]
    (DOCS / "learning-graph/data.js").write_text("\n".join(out), encoding="utf-8")
    print(f"学习图谱：{len(nodes)} 个概念，{len(edges)} 条先修关系，{len(CATS)} 个类别")


if __name__ == "__main__":
    main()
