#!/bin/bash
# 第 3 章实验数据：在家目录下生成 15 个“乱放”的文件和一份整理要求
# 用法：bash make_messy.sh        （可重复运行，会先删除上次生成的同名文件和 ~/xinghuo）
set -e
cd ~
rm -rf xinghuo train.py predict.py utils.py app.py reviews_2025.csv reviews_2026.csv stopwords.txt \
       model_v1.pkl model_v2.pkl train_1029.log train_1030.log app.log 笔记.txt 截图1.png 截图2.png 整理要求.txt

for f in train predict utils app; do
  printf '# %s.py  星火小组 · 评论情感分析\nprint("%s")\n' "$f" "$f" > "$f.py"
done
# 评论数据：每行一条“评论,标签”，2025 年的约 1.5 MB，2026 年的约 1.2 MB
gen_csv() {  # 参数：文件名 行数
  { echo "text,label"
    for i in $(seq 1 "$2"); do
      if (( i % 3 )); then echo "这款耳机音质很好，佩戴也舒服，第${i}条好评,1"
      else echo "物流太慢了，包装也有破损，第${i}条差评,0"; fi
    done; } > "$1"
}
gen_csv reviews_2025.csv 24000
gen_csv reviews_2026.csv 19000
printf '的\n了\n是\n在\n和\n也\n就\n都\n' > stopwords.txt
# 模型文件：Python pickle 格式的文件头 + 随机内容
{ printf '\x80\x04\x95'; head -c 3145725 /dev/urandom; } > model_v1.pkl    # 3 MB
{ printf '\x80\x04\x95'; head -c 5242877 /dev/urandom; } > model_v2.pkl    # 5 MB
for d in 1029 1030; do
  for e in 1 2 3; do echo "2026-10-${d:2:2} 10:0${e}:00 epoch $e loss 0.$((70 - e * 9))"; done > "train_$d.log"
done
printf '2026-11-01 09:00:01 INFO 服务启动，监听 8000 端口\n2026-11-01 09:05:12 ERROR 模型文件读取失败\n' > app.log
printf '待办：整理目录；备份模型；写部署文档\n' > 笔记.txt
# 截图：PNG 文件头（1280×720）+ 随机内容
PNGHEAD='\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x05\x00\x00\x00\x02\xd0\x08\x06\x00\x00\x00'
{ printf "$PNGHEAD"; head -c 204771 /dev/urandom; } > 截图1.png
{ printf "$PNGHEAD"; head -c 153571 /dev/urandom; } > 截图2.png
cat > 整理要求.txt <<'TXT'
在家目录下建 xinghuo 目录，里面建 code data models logs docs 五个子目录：
  .py 文件 → code    .csv 和 stopwords.txt → data
  .pkl → models      .log → logs        其余 → docs
提示：mkdir -p xinghuo/{code,data,models,logs,docs} 一次建好；mv *.py xinghuo/code/
TXT
# 设定修改时间，供实验 3-2 按时间查找（相对今天）
touch -d '20 days ago' reviews_2025.csv 截图1.png
touch -d '15 days ago' model_v1.pkl train_1029.log
touch -d '10 days ago' stopwords.txt 截图2.png
touch -d '3 days ago'  train_1030.log 笔记.txt
touch -d '2 days ago'  reviews_2026.csv
touch -d '1 day ago'   model_v2.pkl
echo "已生成 15 个文件和 整理要求.txt，运行 ls -l 看看"
