#!/usr/bin/env bash
# CPU dry run of the Modal P2R session (scripts/p2r_modal_session.sh, both phases, then the once-only refusals).
# Test only; run through scripts/log_run.py.
#   MODAL_PY=<python with the modal client> bash tests/p2r_modal_dry/run_dry.sh <sandbox dir> [full|wrongtag]
# The containers are simulated: each phase gets its own fresh HOME (<sandbox>/homeA, homeB, ...); the volume is
# <sandbox>/vol. The environment each phase receives comes from scripts/p2r_modal.py itself (session_env, plan_b),
# with the paths moved into the sandbox. Origin is a local bare clone of this repository with tag prereg-P2R deleted
# (phase A creates and pushes it; 'wrongtag' puts it on the wrong commit). Stub sudo/shutdown/nvidia-smi are first on
# PATH (the frozen driver's auto-stop calls `sudo shutdown -h now`). DRYRUN=1: pythia-70m is the measured model, the
# P2R models get configs and tokenizers only (check-cache --only-present), and the environment is a wrapper around
# the project's CPU venv (tests/p2r_bootstrap_dry/venv_hook.sh). The frozen driver runs in its non-DRY path.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); REPO=$(cd "$HERE/../.." && pwd); BOOT=$REPO/tests/p2r_bootstrap_dry
SB=${1:?sandbox dir}; MODE=${2:-full}; MPY=${MODAL_PY:?MODAL_PY}
TAG_SHA=005767724aa9012d1483c41ee122a715a6566cea
R=$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n'); GH=ghp_DRY${R}gh; HF=hf_DRY${R}hf   # random per run: never in any file unless leaked
case "$MODE" in full|wrongtag) ;; *) echo "mode?"; exit 2;; esac
rm -rf "$SB"; mkdir -p "$SB/vol"
git clone -q --bare "$REPO" "$SB/origin.git"
git -C "$SB/origin.git" tag -d prereg-P2R > /dev/null 2>&1 || true
git -C "$SB/origin.git" branch -D p2r-gpu-session > /dev/null 2>&1 || true
[ "$MODE" = wrongtag ] && git -C "$SB/origin.git" tag prereg-P2R "$TAG_SHA~1"
export STUB_LOG=$SB/stubs.log; : > "$STUB_LOG"
# the environment p2r_modal.py gives each phase, as KEY=VALUE lines (paths then moved into the sandbox)
envfile() { "$MPY" - "$REPO/scripts" "$1" <<'EOF'
import sys; sys.path.insert(0, sys.argv[1]); import p2r_modal as m
for k, v in sorted(m.session_env({}, int(sys.argv[2])).items()): print(f"{k}={v}")
EOF
}
phase() {  # $1 = A|B, $2 = home dir, $3 = hard_min
  local H=$SB/$2; mkdir -p "$H"
  local E; E=$(envfile "$3") || { echo "p2r_modal.py env failed"; return 99; }
  local -a ENVV=(); while IFS='=' read -r k v; do
    case "$k" in HOME) v=$H;; P2R_VOL) v=$SB/vol;; HF_HOME) v=$SB/vol/hf;; P2R_VENV) v=/nonexistent;; esac; ENVV+=("$k=$v"); done <<< "$E"
  ( cd "$H" && unset VIRTUAL_ENV PYTHONPATH HF_HOME && env "${ENVV[@]}" PATH="$BOOT/stubs:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" \
      GH_TOKEN=$GH HF_TOKEN=$HF STUB_LOG="$STUB_LOG" MALLOC_ARENA_MAX=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 \
      DRYRUN=1 REPO_URL="$SB/origin.git" DRY_HOOKS="$BOOT" PROJECT_VENV="$REPO/.venv" MIN_FREE_GB=1 \
      bash "$REPO/scripts/p2r_modal_session.sh" "$1" )
}
# Each phase is a fresh container on Modal: once a phase is over, its clones are deleted (its logs are kept); this
# test machine's disk allowance holds only about two checkouts at a time.
slim() { rm -rf "$SB/$1/depth-law" "$SB/$1/depth-law-sync" "$SB/$1/p2r_verify"; }
ok=1
chk() { if eval "$2"; then echo "CHECK OK   $1"; else echo "CHECK FAIL $1"; ok=0; fi; }
T0=$(date +%s); RUNSTART=$(date -u +%Y%m%dT%H%M%SZ)
echo "== phase A"; phase A homeA 0; RCA=$?
echo "== phase A exit $RCA after $(( $(date +%s) - T0 )) s"
LOGA=$(ls "$SB"/homeA/p2r_logs/phaseA_*.log | tail -1); slim homeA
if [ "$MODE" = wrongtag ]; then
  chk "phase A refused (exit 1) at the tag" '[ "$RCA" = 1 ] && grep -q "FATAL: origin.s prereg-P2R points to" "$LOGA"'
  chk "no sync branch created" '! git -C "$SB/origin.git" rev-parse -q --verify refs/heads/p2r-gpu-session > /dev/null'
else
  SPENT=$("$MPY" -c "import json; print(json.load(open('$SB/vol/p2r_phaseA_done.json'))['phase_a_usd_at_budget_rate'])" 2> /dev/null || echo NONE)
  HARD=$("$MPY" - "$REPO/scripts" "$SPENT" <<'EOF'
import sys; sys.path.insert(0, sys.argv[1]); import p2r_modal as m; print(m.plan_b(float(sys.argv[2])))
EOF
)
  echo "== phase A cost USD $SPENT at the budget rate -> phase B hard stop $HARD min (p2r_modal.plan_b)"
  T1=$(date +%s)
  echo "== phase B"; phase B homeB "${HARD:-0}"; RCB=$?
  echo "== phase B exit $RCB after $(( $(date +%s) - T1 )) s"
  LOGB=$(ls "$SB"/homeB/p2r_logs/phaseB_*.log | tail -1)
  DL=$(for f in "$SB"/homeB/depth-law/results/logs/p2_gpu_run_*.log; do b=$(basename "$f" .log); [[ "${b#p2_gpu_run_}" > "$RUNSTART" ]] && echo "$f"; done 2> /dev/null | sort | tail -1)
  [ -n "$DL" ] && echo "== driver auto-stop subshell left to expire (stub shutdown only): $(grep -o 'auto-stop armed: [0-9]* min (pid [0-9]*)' "$DL")"
  [ -n "$DL" ] && cp "$DL" "$SB/driver_log.txt"; DL=$SB/driver_log.txt; slim homeB
  echo "== phase B again (must refuse)"; phase B homeB2 "$HARD" > "$SB/rerunB.txt" 2>&1; RCB2=$?; slim homeB2
  echo "== phase A again (must refuse)"; phase A homeA2 0 > "$SB/rerunA.txt" 2>&1; RCA2=$?; slim homeA2
  chk "phase A exit 0" '[ "$RCA" = 0 ]'
  chk "tag prereg-P2R pushed to the bare repo at $TAG_SHA" '[ "$(git -C "$SB/origin.git" rev-parse prereg-P2R 2>/dev/null)" = "$TAG_SHA" ]'
  chk "frozen hashes checked in both phases (>= 18 OK lines each)" '[ "$(grep -c ": OK$" "$LOGA")" -ge 18 ] && [ "$(grep -c ": OK$" "$LOGB")" -ge 18 ]'
  chk "check-hub OK on the real pins (24 files)" 'grep -q "check-hub: OK (24 files compared)" "$LOGA"'
  FIRST=$(git -C "$SB/origin.git" rev-list --reverse master..p2r-gpu-session | awk 'NR == 1')
  TREE=$(git -C "$SB/origin.git" ls-tree -r --name-only "$FIRST")
  chk "first branch commit holds the Modal deviation note and nothing downloaded or checked" 'grep -q "_p2r_preflight/D-P2R-.*-modal.md" <<< "$TREE" && ! grep -q "_p2r_preflight/hub_observed" <<< "$TREE" && ! grep -q "_p2r_preflight/weights_observed" <<< "$TREE"'
  chk "that commit is older than the download step" '[ "$(git -C "$SB/origin.git" log -1 --format=%ct "$FIRST")" -le "$(date -d "$(grep -m1 "STEP A5" "$LOGA" | cut -c2-21)" +%s)" ]'
  chk "phase B hard stop from plan_b >= 70 min" '[ "${HARD:-0}" -ge 70 ]'
  chk "phase B exit 0" '[ "$RCB" = 0 ]'
  chk "driver non-DRY path, finished, pilot projected" 'grep -q "start DRY=0" "$DL" && grep -q "finished after" "$DL" && grep -q "pilot projection (min)" "$DL"'
  chk "driver budget = phase B minutes left - 10, under the hard stop" 'grep -q "driver minute budget [0-9]* (= left - 10" "$LOGB"'
  chk "verify script printed SAFE TO DESTROY THE VM: YES" 'grep -q "^SAFE TO DESTROY THE VM: YES" "$SB/homeB/p2r_logs/verify.txt"'
  chk "final box: RESULTS SAFE ON GITHUB: YES" 'grep -q "## RESULTS SAFE ON GITHUB: YES" "$LOGB"'
  chk "volume copy of phase B outputs (results/P2 + preflight)" 'ls -d "$SB"/vol/p2r_out/phaseB_*/results/P2 "$SB"/vol/p2r_out/phaseB_*/p2_syncdest/_p2r_preflight > /dev/null 2>&1'
  chk "second phase B refused (exit 1, already started)" '[ "$RCB2" = 1 ] && grep -q "phase B already started once" "$SB/rerunB.txt"'
  chk "second phase A refused (exit 1, branch exists)" '[ "$RCA2" = 1 ] && grep -q "branch p2r-gpu-session already exists" "$SB/rerunA.txt"'
fi
LEAK=$(grep -rlaF -e "$GH" -e "$HF" "$SB" 2> /dev/null | head -3); [ -n "$LEAK" ] && echo "   token found in: $LEAK"
chk "no token value in any sandbox file (logs, git configs, volume)" '[ -z "$LEAK" ]'
echo "== $MODE: $([ $ok = 1 ] && echo ALL CHECKS PASSED || echo SOME CHECKS FAILED)"
[ $ok = 1 ]
