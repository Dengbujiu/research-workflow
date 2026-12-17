#!/bin/bash
# 建一个科研项目的骨架。
#
#   ./init-project.sh ~/Code/my-new-paper
#   ./init-project.sh .                     # 在当前目录建
#
# 已存在的文件不会被覆盖——在已有项目里跑也安全，只补缺的。

set -euo pipefail

DEST="${1:?用法: init-project.sh <项目目录>}"
TPL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../assets/templates" && pwd)"

mkdir -p "$DEST"/{anchor,related_work,ideas,复现,experiment,DataSet,paper}
cd "$DEST"

put() { # $1=模板名 $2=目标路径
  if [ -e "$2" ] || [ -L "$2" ]; then
    echo "  ·  $2  已存在，跳过"
  else
    cp "$TPL/$1" "$2"
    echo "  +  $2"
  fi
}

put AGENTS.md      AGENTS.md
put handoff.md     handoff.md
put brainstorm.md  brainstorm.md
put dataset.md     dataset.md
put notes.md       anchor/notes.md
put matrix.md      related_work/matrix.md
put index.md       ideas/index.md
put results.md     experiment/results.md
put evaluation.md  experiment/evaluation.md

# .gitignore：数据和大文件别进版本库
if [ ! -e .gitignore ]; then
  cat > .gitignore <<'EOF'
DataSet/
anchor/paper.pdf
anchor/source/
.research-local/
related_work/*/paper.pdf
related_work/*/source/
experiment/*/checkpoints/
experiment/*/*.pt
*.orig
.shot-tmp/
__pycache__/
EOF
  echo "  +  .gitignore"
else
  echo "  ·  保留已有 .gitignore，请核对论文、数据和 .research-local/ 的忽略规则。"
fi

cat <<EOF

骨架建好了：$(pwd)

在 AGENTS.md 中记录确认过的主线、锚点和研究限制，未知项记为待定。
已有项目先读 handoff.md，按当前任务继续。精读、调研、复现和讨论可以并行。
有进展时更新 handoff.md。
EOF
