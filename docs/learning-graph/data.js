// 学习图谱数据：由编者整理，概念与定义取自附录 D 术语表
// 改完后运行 python tools/graph_text.py，检查数据并更新 index.md 里的文字版
var CATS = ["示例类别一", "示例类别二"];
var CHAPTERS = ["", "认识 Linux", "命令行", "文件与目录", "文本处理", "用户与权限", "软件与容器", "进程与服务", "磁盘与监控", "网络与远程", "Shell 脚本"];
var CHDIRS = ["", "01-intro", "02-command-line", "03-files", "04-text", "05-users", "06-packages", "07-processes", "08-storage", "09-network", "10-shell-script"];
var NODES = [
  {"id": "示例术语", "ch": 1, "cat": 0, "a": "g-示例术语", "d": "这里是术语表中的定义，鼠标悬停时显示"},
  {"id": "另一个术语", "ch": 1, "cat": 1, "a": "g-另一个术语", "d": "以示例术语为基础的概念"}
];
var EDGES = [["示例术语", "另一个术语"]];
