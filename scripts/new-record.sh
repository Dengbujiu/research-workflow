#!/usr/bin/env bash
# Run from the research project root. Only create the requested record.
set -euo pipefail
usage() {
  echo "Usage: new-record.sh anchor|matrix|paper OR notes|reproduction|idea|experiment NAME" >&2
  exit 2
}
tpl="$(cd "$(dirname "$0")/../assets/templates" && pwd)"
[[ -f AGENTS.md && -f handoff.md ]] || { echo "Run from an initialized research project" >&2; exit 1; }
case ${1:-} in
  anchor|matrix|paper) [[ $# == 1 ]] || usage ;;
  notes|reproduction|idea|experiment)
    [[ $# == 2 && $2 =~ ^[[:alnum:]_-][[:alnum:]_.-]*$ && $2 != *. ]] || usage ;;
  *) usage ;;
esac
case $1 in
  anchor) src=anchor-notes; dst=anchor/notes.md ;;
  matrix) src=matrix; dst=related_work/matrix.md ;;
  notes) src=notes; dst="related_work/$2/notes.md" ;;
  reproduction) src=reproduction; dst="复现/$2.md" ;;
  idea) [[ $2 =~ ^I[0-9]+$ ]] || usage; src=idea; dst="ideas/$2.md" ;;
  experiment)
    shopt -s nocasematch
    case "$2" in evaluation|results) usage ;; esac
    src=experiment; dst="experiment/$2.md" ;;
  paper) src=paper; dst=paper/outline.md ;;
esac
dir=${dst%/*}
for path in "${dst%%/*}" "$dir" "$dst"; do
  [[ ! -L $path ]] || { echo "Refusing symlink: $path" >&2; exit 1; }
done
mkdir -p "$dir"
if [[ -e $dst ]]; then
  [[ -f $dst ]] || exit 1
  echo "已有记录，保留原文：$dst"
else
  set -C
  cat < "$tpl/$src.md" > "$dst"
  echo "已创建：$dst"
fi
