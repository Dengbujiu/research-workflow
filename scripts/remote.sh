#!/usr/bin/env bash
# Run from the local research project's root with Bash 4+.
set -euo pipefail
umask 077
export MSYS_NO_PATHCONV=1
die() { echo "$*" >&2; exit 1; }
usage='remote.sh setup HOST /absolute/root | check | sync ID PATH... | start ID | status ID | collect ID'
action=${1:-}
[[ -n $action ]] || die "$usage"
shift
cfg=.research-local
validate() {
  [[ $host =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]] || die "Use an SSH config alias"
  [[ $root =~ ^/[a-zA-Z0-9_][a-zA-Z0-9_./-]*$ && $root != *..* ]] || die "Invalid remote root"
}
if [[ $action == setup ]]; then
  [[ $# == 2 ]] || die "$usage"
  host=$1 root=$2
  validate
  mkdir "$cfg" || die "Existing configuration preserved"
  printf '*\n' > "$cfg/.gitignore"
  printf '%s\n%s\n' "$host" "$root" > "$cfg/server"
  exit
fi
mapfile -t settings < "$cfg/server"
host=${settings[0]} root=${settings[1]}
validate
remote() { ssh -T -o BatchMode=yes -o ConnectTimeout=12 "$host" "$1"; }
if [[ $action == check ]]; then
  remote 'set -e; hostname; command -v bash tar tmux; tmux -V; if command -v nvidia-smi; then nvidia-smi; else echo "nvidia-smi unavailable"; fi'
  exit
fi
id=${1:-}
[[ $id =~ ^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$ ]] || die "$usage"
shift
run="$root/runs/$id"
session="rw-$id"
case $action in
  sync)
    (( $# )) || die "$usage"
    [[ -z $(git rev-parse --show-prefix) ]] || die "Run from project root"
    for path in "$@"; do
      [[ $path =~ ^[A-Za-z0-9_][A-Za-z0-9_./-]*$ && $path != *..* ]] || die "Invalid path: $path"
      case "$path/" in
        anchor/*|ideas/*|related_work/*|DataSet/*|checkpoints/*|logs/*|outputs/*) die "Excluded: $path";;
      esac
    done
    sha=$(git rev-parse --verify HEAD)
    [[ -z $(git status --porcelain -- "$@") ]] || die "Commit selected paths first"
    git -c core.autocrlf=false archive "$sha" -- "$@" |
      remote "set -e; mkdir -p '$root/runs'; mkdir '$run'; cd '$run'; mkdir code artifacts; tar -xf - -C code"
    remote "cd '$run' && test -f code/train.sh && echo $sha > revision" || die "Check transfer and include train.sh"
    echo "$id $sha"
    ;;
  start)
    remote "set -e; cd '$run'; test -s revision; mkdir started; cat > runner.sh; tmux new-session -d -s '$session' -c '$run' 'bash runner.sh'" <<'RUNNER'
export RUN_DIR="$PWD/artifacts"
export DATA_DIR="$(dirname "$(dirname "$PWD")")/DataSet"
(cd code && bash train.sh) > train.log 2>&1
rc=$?
printf '%s\n' "$rc" > exit.tmp && mv exit.tmp exit.code
exit "$rc"
RUNNER
    ;;
  status)
    remote "set -e; cd '$run'; cat revision
      if test -f exit.code; then echo exit=\$(cat exit.code)
      elif tmux has-session -t '=$session' 2>/dev/null; then echo running
      elif test -d started; then echo interrupted-or-unknown
      else echo ready; fi
      if test -f train.log; then tail -n 40 train.log; fi"
    ;;
  collect)
    out="$cfg/results/$id"
    mkdir -p "$out"
    dest=$(mktemp -d "$out/snapshot.XXXXXXXX")
    echo "$dest"
    remote "cd '$run' && cat revision" > "$dest/revision"
    remote "cd '$run' && tail -n 200 train.log" > "$dest/train.log"
    remote "cd '$run' && test -f exit.code && cat exit.code" > "$dest/exit.code" || die "No confirmed exit, snapshot incomplete"
    remote "cd '$run' && test -f artifacts/metrics.json && cat artifacts/metrics.json" > "$dest/metrics.tmp" || die "Metrics unavailable"
    mv "$dest/metrics.tmp" "$dest/metrics.json"
    ;;
  *) die "$usage";;
esac
