#!/usr/bin/env bash
set -euo pipefail
scripts="$(cd "$(dirname "$0")/../scripts" && pwd)"
tmp=$(mktemp -d /tmp/project.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
bash "$scripts/init-project.sh" "科研 demo" >/dev/null
cd "科研 demo"
git init -q
for f in AGENTS.md handoff.md brainstorm.md dataset.md anchor/notes.md related_work/matrix.md ideas/index.md experiment/{evaluation,results}.md; do
  test -s "$f"
  echo custom > "$f"
done
test -d paper && test -d 复现
test ! -e ideas/I001.md
for path in anchor/paper.pdf anchor/source/file.tex .research-local/server; do
  git check-ignore -q "$path"
done
echo custom > .gitignore
bash "$scripts/init-project.sh" . >/dev/null
for f in .gitignore *.md */*.md; do grep -qx custom "$f"; done

# Fake PDF-only responses. No network or rate-limit delay in tests.
curl() {
  case "$*" in
    *e-print*) return 22 ;;
    *invalid*) echo html > "${!#}" ;;
    *) echo "%PDF-test $*" > "${!#}" ;;
  esac
}
sleep() { :; }
export -f curl sleep
fetch() { bash "$scripts/fetch-paper.sh" "$@" >/dev/null; }
if fetch invalid --anchor; then exit 1; fi
test ! -e anchor/paper.pdf
fetch 2301.11305 --anchor
if fetch 1706.03762 --anchor; then exit 1; fi
grep -q 2301.11305 anchor/paper.pdf
grep -qx custom anchor/notes.md
fetch 1706.03762 attention
grep -q 1706.03762 related_work/attention/paper.pdf
echo PASS
