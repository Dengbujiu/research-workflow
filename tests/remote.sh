#!/usr/bin/env bash
# Offline integration test using local SSH and synchronous tmux substitutes.
set -euo pipefail
rw="$(cd "$(dirname "$0")/.." && pwd)/scripts/remote.sh"
tmp=$(mktemp -d /tmp/rw.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
git init -q
ssh() { bash -c "${!#}"; }
tmux() {
  case $1 in
    new-session) bash runner.sh || true ;;
    -V) echo mock ;;
    *) return 1 ;;
  esac
}
export -f ssh tmux
run() { bash "$rw" "$@"; }
reject() { if run "$@"; then echo "Unexpected success" >&2; exit 1; fi; }
reject setup -bad /tmp
run setup test "$tmp/server"
reject setup test /different
git check-ignore .research-local/server
cat > train.sh <<'EOF'
echo training
echo '{"score":1}' > "$RUN_DIR/metrics.json"
exit 7
EOF
mkdir related_work anchor ideas
echo local > anchor/notes.md
echo local > ideas/index.md
echo private > related_work/note
git add train.sh related_work anchor ideas
git -c user.name=Test -c user.email=test@example.invalid commit -qm initial
reject sync ../test train.sh
reject sync unsafe related_work
reject sync notes train.sh anchor
reject sync private train.sh ideas/index.md
run sync baseline train.sh
test ! -e server/runs/baseline/code/related_work
reject sync baseline train.sh
run status baseline | grep ready
run start baseline
reject start baseline
run status baseline | grep exit=7
run collect baseline
cmp server/runs/baseline/artifacts/metrics.json .research-local/results/baseline/*/metrics.json
echo 'exit 0' > train.sh
reject sync dirty train.sh
git add train.sh
git -c user.name=Test -c user.email=test@example.invalid commit -qm success
run sync success train.sh
run start success
run status success | grep exit=0
reject collect success
echo PASS
