// 生成第 4 章实验用的 Nginx 访问日志 access.log（固定随机种子，每次生成的内容完全相同）
// 用法：node gen_access_log.js > access.log
// 网页模拟终端“日志侦探”场景里用的是同一段代码，所以书上的答案、模拟终端、真实 Ubuntu 三者一致。
function genAccessLog() {
  var s = 20261101;
  function rnd() { s |= 0; s = s + 0x6D2B79F5 | 0; var t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }
  function pick(a) { return a[Math.floor(rnd() * a.length)]; }
  function wpick(items, w) { var sum = 0, i; for (i = 0; i < w.length; i++) sum += w[i]; var r = rnd() * sum; for (i = 0; i < w.length; i++) { r -= w[i]; if (r < 0) return items[i]; } return items[items.length - 1]; }
  function p2(n) { return (n < 10 ? "0" : "") + n; }
  var IPS = [], IPW = [];
  for (var k = 0; k < 36; k++) { IPS.push((k % 3 === 0 ? "114.86." : k % 3 === 1 ? "223.104." : "36.112.") + (10 + k * 7 % 200) + "." + (20 + k * 13 % 230)); IPW.push(k < 5 ? [42, 35, 30, 26, 22][k] : 3 + k % 7); }
  var UA = ["Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0", "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0) Mobile/15E148",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_6) Safari/605.1.15", "python-requests/2.32.3"];
  var PAGES = [["GET", "/", 200, 1532], ["GET", "/static/app.js", 200, 8841], ["GET", "/static/style.css", 200, 2310], ["POST", "/api/predict", 200, 64],
    ["GET", "/favicon.ico", 200, 4286], ["GET", "/history", 200, 3120], ["GET", "/about", 200, 1980], ["GET", "/static/logo.png", 304, 0], ["GET", "/hsitory", 404, 162]];
  var PW = [20, 12, 12, 40, 6, 6, 3, 4, 1];
  var HW = [2, 1, 1, 1, 1, 1, 2, 4, 6, 8, 9, 9, 8, 8, 9, 9, 8, 8, 9, 10, 10, 9, 6, 4];
  var rec = [], i;
  for (i = 0; i < 4800; i++) {
    var h = wpick([0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23], HW), t = h * 3600 + Math.floor(rnd() * 3600);
    var pg = wpick(PAGES, PW), st = pg[2], size = pg[3];
    if (pg[1] === "/api/predict") { size = 52 + Math.floor(rnd() * 30); if (t >= 14 * 3600 + 300 && t < 14 * 3600 + 2400 && rnd() < 0.7) { st = 500; size = 182; } }
    rec.push([t, wpick(IPS, IPW), pg[0], pg[1], st, size, pick(UA)]);
  }
  var SCAN = ["/wp-login.php", "/admin", "/.env", "/phpmyadmin/", "/config.php", "/.git/config", "/backup.zip", "/shell.php"];
  for (i = 0; i < 160; i++) rec.push([3 * 3600 + 120 + i * 9 + Math.floor(rnd() * 8), "45.155.205.233", "GET", SCAN[i % SCAN.length], 404, 162, "zgrab/0.x"]);
  for (i = 0; i < 40; i++) rec.push([Math.floor(rnd() * 86400), pick(IPS), "GET", "/static/old.js", 404, 162, pick(UA)]);
  rec.sort(function (a, b) { return a[0] - b[0]; });
  return rec.map(function (r) {
    var t = r[0];
    return r[1] + ' - - [01/Nov/2026:' + p2(Math.floor(t / 3600)) + ':' + p2(Math.floor(t % 3600 / 60)) + ':' + p2(t % 60) + ' +0800] "' + r[2] + ' ' + r[3] + ' HTTP/1.1" ' + r[4] + ' ' + r[5] + ' "-" "' + r[6] + '"';
  }).join("\n") + "\n";
}
if (typeof module !== "undefined" && require.main === module) process.stdout.write(genAccessLog());
if (typeof module !== "undefined") module.exports = genAccessLog;
