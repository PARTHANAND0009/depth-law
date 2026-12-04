#!/usr/bin/env bash
# P2R GPU session on Modal (scripts/p2r_modal.py runs this inside Modal containers). NOT frozen. It runs the frozen
# steps of reports/p2r/GPU_RUNBOOK_P2R.md with the frozen code at tag prereg-P2R, split in two phases:
#   A  (CPU container, no GPU billed): runbook steps 6-8: run checkout + tag + frozen hashes, sync branch + deviation
#      note (pushed before any weights are downloaded), HF access, check-hub, pinned-commit downloads into the Modal
#      volume, set-ref, check-cache, attention check. Ends with _p2r_preflight/phaseA_done.json on the branch.
#   B  (RTX-PRO-6000 container): GPU and driver check, run checkout at the tag + hashes, runbook steps 8b-12: patching
#      tests, sync loop, budget, check-cache again, the frozen driver (under `timeout` at its own minute budget, so the
#      budget stop also ends the run here), copy-back, verification from a fresh clone of the branch.
# Differences from the runbook: reports/pending_frozen_changes/P2R/D-P2R-modal.md (pushed in phase A, step A4).
#   bash p2r_modal_session.sh A|B
# Env (set by scripts/p2r_modal.py): GH_TOKEN, HF_TOKEN (Modal secret p2r-tokens), P2R_VOL (volume mount), HF_HOME,
#   P2R_VENV (environment built into the image), P2R_CAP_USD, P2R_RATE_A_USD_H, P2R_RATE_B_USD_H, P2R_MARGIN_USD,
#   P2R_HARD_MIN (phase B: the Modal function timeout, minutes). Test only: DRYRUN=1 (tests/p2r_modal_dry/run_dry.sh).
# Tokens: never printed, never in a URL, never written to disk (git reads $GH_TOKEN through a credential helper).
set -Eeuo pipefail
umask 022
export GIT_TERMINAL_PROMPT=0 HF_HUB_DISABLE_PROGRESS_BARS=1 PYTHONUNBUFFERED=1
PHASE=${1:?phase A or B}
case "$PHASE" in A|B) ;; *) echo "FATAL: phase must be A or B"; exit 2;; esac

REPO_URL=${REPO_URL:-https://github.com/PARTHANAND0009/depth-law.git}
TAG=prereg-P2R
TAG_SHA=005767724aa9012d1483c41ee122a715a6566cea
AMEND=prereg/amendments/A_P2R_new_families
AMEND_SHA=9d97d157dbf374f36519642dce2debe3ad6796b374413a20856ee58b32cbc6a1
BRANCH=p2r-gpu-session
DRIVER_RATE=207.36; MARGIN_MIN=10; MIN_FREE_GB=${MIN_FREE_GB:-20}
DRYRUN=${DRYRUN:-0}
P2R_MODELS="google/gemma-2-9b mistralai/Mistral-7B-v0.1"   # frozen order (amendment section 3)
TEST_MODELS=$P2R_MODELS; ONLY=""
if [ "$DRYRUN" = 1 ]; then TEST_MODELS=${DRY_TEST_MODELS:-EleutherAI/pythia-70m}; ONLY=--only-present; fi
VOL=${P2R_VOL:?P2R_VOL}; export HF_HOME=${HF_HOME:-$VOL/hf}
RUN=$HOME/depth-law; SYNC=$HOME/depth-law-sync; P=$SYNC/p2_syncdest/_p2r_preflight; V=$HOME/p2r_verify
LOGDIR=$HOME/p2r_logs; TS=$(date -u +%Y%m%dT%H%M%SZ); LOG=$LOGDIR/phase${PHASE}_$TS.log
mkdir -p "$LOGDIR" "$VOL/p2r_logs"
exec > >(tee -a "$LOG") 2>&1
T0=$(date +%s); STAGE=early; SYNC_PID=""
SELF_SHA=$(sha256sum "$0" | cut -c1-64)

now() { date -u +%FT%TZ; }
el() { local s=$(( $(date +%s) - T0 )); printf '%dm%02ds' $((s / 60)) $((s % 60)); }
step() { echo; echo "[$(now)] [+$(el)] ===== PHASE $PHASE STEP $*"; }
info() { echo "[$(now)] [+$(el)]   $*"; }
save_log() { if [ -d "$P" ]; then cp "$LOG" "$P/phase${PHASE}.log" 2>/dev/null || true; fi; cp "$LOG" "$VOL/p2r_logs/" 2>/dev/null || true; }
stop_bg() { if [ -n "$SYNC_PID" ]; then kill -TERM -- "-$SYNC_PID" 2>/dev/null || true; SYNC_PID=""; sleep 1; fi; }
push_once() { ( cd "$SYNC" && ONCE=1 timeout 180 bash scripts/p2_push_loop.sh "$RUN" "$SYNC" "$BRANCH" ) || true; }
on_origin() { [ "$(git -C "$SYNC" ls-remote origin "refs/heads/$BRANCH" | cut -f1)" = "$(git -C "$SYNC" rev-parse HEAD)" ]; }
to_volume() {  # second copy of everything this session produced, on the Modal volume (kept if GitHub fails)
  local d=$VOL/p2r_out/phase${PHASE}_$TS; mkdir -p "$d"
  if [ -d "$RUN" ]; then ( cd "$RUN" && for x in results/P2 results/P2smoke results/logs deviations_pending; do [ -e "$x" ] && rsync -aR "$x" "$d/"; done ) || true; fi
  [ -d "$SYNC/p2_syncdest" ] && rsync -a "$SYNC/p2_syncdest" "$d/" || true
  cp "$LOG" "$d/" 2>/dev/null || true
}
final_push() { [ -d "$SYNC/.git" ] || return 0; stop_bg; save_log; push_once; }
banner() { echo; echo "####################################################################"; for l in "$@"; do echo "## $l"; done
           echo "####################################################################"; }
die() {
  trap - ERR
  echo "[$(now)] [+$(el)] FATAL: $*"
  if [ "$STAGE" = early ]; then
    if [ "$PHASE" = A ]; then what="Nothing of the P2R protocol has run (nothing was pushed or downloaded)."
    else what="Phase B stopped before its start marker: nothing was measured (phase A's files are on branch $BRANCH)."; fi
    banner "FATAL (phase $PHASE): $*" "$what" \
           "Send Claude a screenshot of this box."
  else
    final_push; to_volume
    banner "FATAL (phase $PHASE): $*" "Logs pushed to branch $BRANCH if the push worked; a copy is on the Modal volume p2r-vol (p2r_out/)." \
           "Do NOT delete the volume p2r-vol and do NOT start the run again. Send Claude a screenshot of this box."
  fi
  sleep 1; exit 1
}
trap 'die "unexpected error at line $LINENO (exit $?)"' ERR
pyok() { "$1" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' 2>/dev/null; }
GITCRED='!f() { test "$1" = get || exit 0; echo username=x-access-token; echo "password=${GH_TOKEN}"; }; f'
g() { git -c credential.helper= -c "credential.helper=$GITCRED" "$@"; }
setcred() { git -C "$1" config credential.helper ""; git -C "$1" config --add credential.helper "$GITCRED"; }
remote_tag() {  # commit the tag on origin points to ("" if absent); peeled for an annotated tag
  local out; out=$(g ls-remote origin "refs/tags/$TAG" "refs/tags/$TAG^{}" 2>/dev/null || true)
  if [[ "$out" == *'^{}'* ]]; then awk '/\^\{\}$/ {print $1}' <<< "$out"; else awk 'NR == 1 {print $1}' <<< "$out"; fi
}
num() { [[ "${!1:-}" =~ ^[0-9]+([.][0-9]+)?$ ]] || die "$1 must be a number, got '${!1:-}'"; }
versions() {
  pyok python3 || die "Python >= 3.11 not available ($(python3 --version 2>&1))"
  RSV=$(rsync --version 2> /dev/null | awk 'NR == 1 {print $3}')
  python3 -c "import sys; v = tuple(int(x) for x in '$RSV'.split('.')[:3]); sys.exit(0 if v >= (3, 2, 3) else 1)" || die "rsync $RSV < 3.2.3 (the driver needs --mkpath)"
  FREE_GB=$(df -Pk "$HOME" | awk 'NR == 2 {print int($4 / 1048576)}')
  [ "$FREE_GB" -ge "$MIN_FREE_GB" ] || die "only $FREE_GB GB free under $HOME; need >= $MIN_FREE_GB GB"
  [ ! -e "$RUN" ] && [ ! -e "$SYNC" ] || die "$RUN or $SYNC already exists: each phase runs once, in a fresh container"
  info "$(python3 --version), git $(git --version | awk '{print $3}'), rsync $RSV, free disk $FREE_GB GB, HF_HOME $HF_HOME"
}
run_checkout() {  # $1 = create: create and push the tag if origin has none (phase A); verify: it must already be there
  g clone -q "$REPO_URL" "$RUN" || die "git clone failed"
  setcred "$RUN"; cd "$RUN"
  g fetch -q --tags origin || die "git fetch --tags failed"
  git cat-file -e "$TAG_SHA^{commit}" 2> /dev/null || die "commit $TAG_SHA is not in the repository"
  local R; R=$(remote_tag)
  if [ -z "$R" ] && [ "$1" = create ]; then
    STAGE=session
    git rev-parse -q --verify "refs/tags/$TAG" > /dev/null && die "a local $TAG exists but origin has none"
    git tag "$TAG" "$TAG_SHA"
    g push -q origin "refs/tags/$TAG" || die "pushing tag $TAG failed (the GitHub token needs Contents: read and write)"
    info "tag $TAG created at $TAG_SHA and pushed"
  elif [ -z "$R" ]; then die "tag $TAG is not on origin (phase A creates it)"
  elif [ "$R" != "$TAG_SHA" ]; then STAGE=session; die "origin's $TAG points to $R, not $TAG_SHA (do not continue; tell Claude)"
  else info "tag $TAG on origin at $TAG_SHA"; fi
  [ "$(remote_tag)" = "$TAG_SHA" ] || die "tag $TAG on origin is not $TAG_SHA after the push"
  [ "$(git rev-parse "$TAG^{commit}")" = "$TAG_SHA" ] || die "local $TAG is not $TAG_SHA"
  git checkout -q --detach "$TAG"
  [ "$(git rev-parse HEAD)" = "$TAG_SHA" ] || die "checkout is not at $TAG_SHA"
  local H; H=$(sha256sum "$AMEND.md" | cut -c1-64)
  [ "$H" = "$AMEND_SHA" ] || die "amendment sha256 $H != $AMEND_SHA"
  info "amendment sha256 $H OK"
  sha256sum -c "$AMEND.sha256" || die "sha256sum -c $AMEND.sha256: FILES CHANGED"
  sha256sum -c prereg/HASH_P2.txt || die "sha256sum -c prereg/HASH_P2.txt: FILES CHANGED"
  [ -z "$(git status --porcelain)" ] || die "run checkout is not clean"
  info "tag verified on origin and locally; all frozen hashes OK"
}
venv_setup() {  # the main environment: built into the Modal image from requirements-gpu.txt at the tag (p2r_modal.py)
  cd "$RUN"
  if [ "$DRYRUN" = 1 ]; then
    bash "${DRY_HOOKS:?DRY_HOOKS}/venv_hook.sh" "$RUN" || die "DRYRUN venv hook failed"
  else
    [ -x "${P2R_VENV:?P2R_VENV}/bin/python" ] || die "image environment $P2R_VENV missing"
    cmp -s "$P2R_VENV/requirements-gpu-at-build.txt" requirements-gpu.txt || die "the image was built from a different requirements-gpu.txt than the tag's"
    ln -s "$P2R_VENV" .venv
    .venv/bin/pip install -q --no-deps --no-build-isolation -e . || die "pip install --no-deps -e . failed"
  fi
  # shellcheck disable=SC1091
  . .venv/bin/activate
  info "environment: $(python -c 'import sys, torch, transformers, huggingface_hub; print("python", sys.version.split()[0], "torch", torch.__version__, "transformers", transformers.__version__, "huggingface_hub", huggingface_hub.__version__)')"
}

# ===============================================================================================================
if [ "$PHASE" = A ]; then
step "A0 inputs"
info "session script sha256 $SELF_SHA; DRYRUN=$DRYRUN; log $LOG"
[ -n "${GH_TOKEN:-}" ] || die "GH_TOKEN is not set (Modal secret p2r-tokens)"
[ -n "${HF_TOKEN:-}" ] || die "HF_TOKEN is not set (Modal secret p2r-tokens)"
num P2R_CAP_USD; num P2R_RATE_A_USD_H; num P2R_RATE_B_USD_H; num P2R_MARGIN_USD
info "cap USD $P2R_CAP_USD (INR 700, amendment section 4); budget rates: phase A USD $P2R_RATE_A_USD_H/h, phase B USD $P2R_RATE_B_USD_H/h; margin USD $P2R_MARGIN_USD"

step "A1 versions and disk"
versions

step "A2 run checkout, tag $TAG, frozen hashes (runbook step 6)"
run_checkout create

step "A3 sync clone, branch $BRANCH, pre-session deviation note (runbook step 7)"
STAGE=session
if g ls-remote --exit-code --heads origin "$BRANCH" > /dev/null 2>&1; then
  die "branch $BRANCH already exists on origin: a P2R session already started. Do not start it again; tell Claude."
fi
g clone -q "$REPO_URL" "$SYNC" || die "git clone (sync) failed"
setcred "$SYNC"
git -C "$SYNC" checkout -q -b "$BRANCH"
git -C "$SYNC" config user.name "p2r-modal"; git -C "$SYNC" config user.email "p2r-modal@localhost"
mkdir -p "$P"
D=$SYNC/reports/pending_frozen_changes/P2R/D-P2R-modal.md
[ -f "$D" ] || die "deviation draft $D missing on master"
{ cat "$D"
  echo "- Session UTC (phase A start): $TS"
  echo "- Session script sha256: $SELF_SHA; master at $(git -C "$SYNC" rev-parse --short HEAD); run checkout $TAG = $TAG_SHA"
  echo "- Cap USD $P2R_CAP_USD; budget rates USD/h: phase A $P2R_RATE_A_USD_H, phase B $P2R_RATE_B_USD_H; margin USD $P2R_MARGIN_USD"
  echo "- Modal image tools commit: ${P2R_TOOLS_COMMIT:-unknown}; $(python3 --version); free disk $FREE_GB GB"
  echo "- Written: $(now) (before any model weights were downloaded)"; } > "$P/D-P2R-$TS-modal.md"
info "wrote $P/D-P2R-$TS-modal.md"
save_log; push_once
on_origin || die "first push of $BRANCH (deviation note) did not reach GitHub (the token needs Contents: read and write)"
info "deviation note pushed to $BRANCH before any download"

step "A4 environment, Hugging Face access, check-hub (runbook step 8, first part)"
venv_setup
# shellcheck disable=SC2086
python - $P2R_MODELS <<'EOF' || die "Hugging Face token or model access check failed (see the lines above)"
import sys
from huggingface_hub import HfApi, auth_check
from huggingface_hub.errors import GatedRepoError
try:
    HfApi().whoami()
    print("HF token: valid")
except Exception as e:
    print(f"FATAL: the HF token is not valid ({type(e).__name__})"); sys.exit(1)
bad = 0
for m in sys.argv[1:]:
    try:
        auth_check(m); print(f"HF access OK: {m}")
    except GatedRepoError:
        print(f"FATAL: no access to {m}: accept the licence at https://huggingface.co/{m} with the token's account"); bad = 1
    except Exception as e:
        print(f"FATAL: access check failed for {m}: {type(e).__name__}: {str(e)[:200]}"); bad = 1
sys.exit(bad)
EOF
python analysis/p2r/p2r_weights_check.py check-hub materials/p2r_weights_pinned.json "$P/hub_observed.json" \
  || die "check-hub: FILES CHANGED or failed (see $P/hub_observed.json); the download was not started"
save_log; push_once

step "A5 pinned-commit downloads into the volume (runbook step 8)"
DRYRUN=$DRYRUN python - <<'EOF' 2>&1 | tee "$LOGDIR/download.log" || die "download failed (see the lines above)"
import json, os, time
from huggingface_hub import snapshot_download
dry = os.environ.get("DRYRUN") == "1"
pin = json.load(open("materials/p2r_weights_pinned.json"))
ign = ["original/*", "*.bin", "*.pth", "*.pt", "*.h5", "*.msgpack", "*.onnx", "*.gguf"]
keep = ["config.json", "generation_config.json", "tokenizer.json", "tokenizer.model", "tokenizer_config.json", "special_tokens_map.json"]
t0 = time.time()
for m in ["google/gemma-2-9b", "mistralai/Mistral-7B-v0.1"]:  # the PINNED commit, whatever main is now
    if dry:   # DRYRUN (test only): configs and tokenizer files, no weights
        snapshot_download(m, revision=pin[m]["main_commit"], allow_patterns=keep)
    else:
        snapshot_download(m, revision=pin[m]["main_commit"], ignore_patterns=ign)
    print(f"downloaded {m} {pin[m]['main_commit'][:8]} after {time.time() - t0:.0f} s", flush=True)
snapshot_download("EleutherAI/pythia-70m", ignore_patterns=ign)
print(f"downloaded EleutherAI/pythia-70m (driver smoke test, as in P2) after {time.time() - t0:.0f} s", flush=True)
EOF
cp "$LOGDIR/download.log" "$P/download.log"

step "A6 set-ref, check-cache, attention check (runbook step 8)"
python analysis/p2r/p2r_weights_check.py set-ref materials/p2r_weights_pinned.json || die "set-ref failed"
# shellcheck disable=SC2086
python analysis/p2r/p2r_weights_check.py check-cache materials/p2r_weights_pinned.json "$P/weights_observed.json" $ONLY \
  || die "check-cache: FILES CHANGED (see $P/weights_observed.json)"
ATT=$P/attention.json HF_HUB_OFFLINE=1 python - <<'EOF' || die "attention check failed"
import json, os, transformers, torch
from transformers import AutoConfig, AutoModelForCausalLM
c = AutoConfig.from_pretrained("google/gemma-2-9b")
c.num_hidden_layers, c.hidden_size, c.intermediate_size, c.num_attention_heads, c.num_key_value_heads, c.head_dim = 1, 64, 64, 2, 1, 32
m = AutoModelForCausalLM.from_config(c)
d = {"transformers": transformers.__version__, "torch": torch.__version__,
     "gemma2_attn_implementation": m.config._attn_implementation, "attn_logit_softcapping": c.attn_logit_softcapping}
print(d); json.dump(d, open(os.environ["ATT"], "w"))
EOF
python -c "import json, sys; d = json.load(open('$P/attention.json')); sys.exit(0 if d['gemma2_attn_implementation'] == 'eager' else 1)" \
  || die "Gemma-2 attention implementation is not eager (see $P/attention.json)"
du -sh "$HF_HOME/hub" 2> /dev/null | cut -f1 | sed 's/^/  HF cache on the volume: /'

step "A7 phase A done marker"
read -r MIN_A SPENT_A <<< "$(python3 -c "m = ($(date +%s) - $T0) / 60 + 1; print(round(m, 1), round(m / 60 * $P2R_RATE_A_USD_H, 4))")"
python3 - "$P/phaseA_done.json" "$TS" "$MIN_A" "$SPENT_A" "$SELF_SHA" <<'EOF'
import json, sys, datetime
f, ts, m, usd, sha = sys.argv[1:]
json.dump({"phase_a_start_utc": ts, "phase_a_end_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
           "phase_a_minutes_incl_1_startup": float(m), "phase_a_usd_at_budget_rate": float(usd), "session_script_sha256": sha}, open(f, "w"), indent=1)
EOF
info "phase A: $MIN_A min, USD $SPENT_A at the budget rate"
save_log; to_volume; push_once
on_origin || die "the phase A push did not reach GitHub"
cp "$P/phaseA_done.json" "$VOL/p2r_phaseA_done.json"
trap - ERR
banner "PHASE A DONE after $(el): tag, hashes, deviation note, weights downloaded and checked" "The GPU phase (B) starts next."
exit 0
fi

# ===============================================================================================================
step "B0 inputs, hard stop"
info "session script sha256 $SELF_SHA; DRYRUN=$DRYRUN; log $LOG"
[ -n "${GH_TOKEN:-}" ] || die "GH_TOKEN is not set (Modal secret p2r-tokens)"
num P2R_CAP_USD; num P2R_RATE_B_USD_H; num P2R_MARGIN_USD; num P2R_HARD_MIN
if [ "$DRYRUN" = 1 ]; then  # the frozen driver's auto-stop calls `sudo shutdown -h now`: it must reach the stubs
  s=$(command -v shutdown || true)
  case "$s" in ""|/sbin/*|/usr/sbin/*|/bin/*|/usr/bin/*) die "DRYRUN needs the stub shutdown first on PATH (found '$s')";; esac
fi
info "hard stop: the Modal function timeout, $P2R_HARD_MIN min after this container started (no OS shutdown on Modal)"

step "B1 GPU and NVIDIA driver"
command -v nvidia-smi > /dev/null || die "nvidia-smi not found: this is not a GPU container"
q=$(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader | awk 'NR == 1')
GPU=$(echo "${q%,*}" | sed 's/ *$//'); DRV=$(echo "${q##*,}" | tr -d ' ')
info "GPU '$GPU', driver $DRV"
[[ "$GPU" == *"RTX PRO 6000"* ]] || die "GPU is '$GPU', not an RTX PRO 6000 (amendment section 4: same GPU type as P2; do not substitute)"
[[ "${DRV%%.*}" =~ ^[0-9]+$ ]] && [ "${DRV%%.*}" -ge 580 ] || die "NVIDIA driver $DRV < 580 (the pinned torch 2.15.0 CUDA 13.2 wheel needs >= 580)"

step "B2 versions and disk"
versions

step "B3 run checkout at $TAG, frozen hashes (runbook step 6)"
run_checkout verify

step "B4 sync branch $BRANCH: phase A done, phase B not started before"
g clone -q --single-branch -b "$BRANCH" "$REPO_URL" "$SYNC" || die "could not clone branch $BRANCH (phase A not done?)"
setcred "$SYNC"
git -C "$SYNC" config user.name "p2r-modal"; git -C "$SYNC" config user.email "p2r-modal@localhost"
[ -f "$P/phaseA_done.json" ] || die "$BRANCH has no _p2r_preflight/phaseA_done.json: phase A did not finish"
[ ! -e "$P/phaseB_started.json" ] || { STAGE=session; die "phase B already started once on $BRANCH (a restart or a second run): not running again. Tell Claude."; }
STAGE=session
SPENT_A=$(python3 -c "import json; print(json.load(open('$P/phaseA_done.json'))['phase_a_usd_at_budget_rate'])")
python3 - "$P/phaseB_started.json" "$TS" "$GPU" "$DRV" "$SELF_SHA" "$P2R_HARD_MIN" <<'EOF'
import json, sys, os
f, ts, gpu, drv, sha, hard = sys.argv[1:]
json.dump({"phase_b_start_utc": ts, "gpu": gpu, "driver": drv, "session_script_sha256": sha, "hard_stop_min": int(float(hard)),
           "modal_task_id": os.environ.get("MODAL_TASK_ID", ""), "modal_region": os.environ.get("MODAL_REGION", ""),
           "modal_cloud": os.environ.get("MODAL_CLOUD_PROVIDER", "")}, open(f, "w"), indent=1)
EOF
save_log; push_once
on_origin || die "the phase B start marker did not reach GitHub"
info "phase B start marker pushed; phase A cost USD $SPENT_A at the budget rate"

step "B5 environment and CUDA"
venv_setup
if [ "$DRYRUN" = 1 ]; then info "DRYRUN: CUDA check skipped"
else
  python -c "import torch; assert torch.cuda.is_available(), 'CUDA not available'; print('torch', torch.__version__, 'cuda', torch.version.cuda, torch.cuda.get_device_name(0))" \
    || die "torch cannot use the GPU (driver $DRV)"
fi

step "B6 60 s sync loop (runbook step 9)"
( trap - ERR; cd "$SYNC" && exec setsid bash scripts/p2_push_loop.sh "$RUN" "$SYNC" "$BRANCH" 60 ) > "$LOGDIR/sync.log" 2>&1 &
SYNC_PID=$!
info "sync loop pid $SYNC_PID -> $LOGDIR/sync.log"

step "B7 patching tests on each model (runbook step 8b)"
export HF_HUB_OFFLINE=1
M=""
for m in $TEST_MODELS; do
  if DEPTHLAW_TEST_MODEL=$m python -m pytest -q -p no:cacheprovider tests/test_depth.py \
       -k "patching_identity or patching_changes_output or final_patch_last_layer_equals_source" > "$P/arch_test_${m##*/}.txt" 2>&1
  then info "arch test OK: $m"; M="$M$m "
  else info "ARCH TEST FAILED: $m (not run in this session: MISSING 'it was not run', rerun-eligible)"; tail -5 "$P/arch_test_${m##*/}.txt"; fi
done
info "models to run: ${M:-none}"
[ -n "${M// /}" ] || die "no model passed the patching tests; the driver is not started"
save_log

step "B8 budget, check-cache again, frozen driver (runbook step 10)"
read -r TOTAL SPENT_B DBUDGET B <<< "$(python3 - <<EOF
import math, time
total = ($P2R_CAP_USD - $SPENT_A - $P2R_MARGIN_USD) / $P2R_RATE_B_USD_H * 60   # phase B minutes the cap allows
spent = (time.time() - $T0) / 60 + 1                                         # + 1 min container start
T = min(math.floor(total - spent), $P2R_HARD_MIN - math.ceil(spent)) - $MARGIN_MIN
B = round((T + 15 + 0.5) * $DRIVER_RATE / 60, 2)   # the frozen driver's minute budget is floor(B / 207.36 * 60) - 15
assert math.floor(B / $DRIVER_RATE * 60) - 15 == T
print(round(total, 1), round(spent, 1), T, B)
EOF
)"
info "phase B: cap allows $TOTAL min (hard stop $P2R_HARD_MIN), $SPENT_B spent; driver minute budget $DBUDGET (= left - $MARGIN_MIN; BALANCE_INR=$B in the driver's 207.36 INR/h units)"
[ "$DBUDGET" -ge 1 ] || die "no minutes left for the driver"
# shellcheck disable=SC2086
python analysis/p2r/p2r_weights_check.py check-cache materials/p2r_weights_pinned.json "$P/weights_observed_at_start.json" $ONLY \
  || die "check-cache before the driver: FILES CHANGED (see $P/weights_observed_at_start.json)"
save_log
info "starting the frozen driver (console: $HOME/p2r_driver_console.txt); it is ended 1 min after its own budget stop"
: > "$HOME/p2r_driver_console.txt"
SKIP_ENV=1 MODELS="$M" BALANCE_INR="$B" SYNC_DEST="$SYNC/p2_syncdest" HF_HUB_OFFLINE=1 \
  timeout -k 30 $(( (DBUDGET + 1) * 60 )) bash scripts/p2_gpu_run.sh > "$HOME/p2r_driver_console.txt" 2>&1 < /dev/null &
DRV_PID=$!
tail -n +1 --pid="$DRV_PID" -f "$HOME/p2r_driver_console.txt" || true
if wait "$DRV_PID"; then DRV_EXIT=0; else DRV_EXIT=$?; fi
NFATAL=$(grep -c FATAL "$HOME/p2r_driver_console.txt" || true)
END=$(grep -E "finished after|BUDGET REACHED" "$HOME/p2r_driver_console.txt" | tail -1 || true)
DL=$(ls -t results/logs/p2_gpu_run_*.log 2> /dev/null | awk 'NR == 1')
[ -z "$END" ] && [ -n "$DL" ] && END=$(grep -E "BUDGET REACHED" "$DL" | tail -1 || true)
info "driver exit $DRV_EXIT$([ "$DRV_EXIT" = 124 ] && echo ' (ended by timeout at its budget)'); FATAL lines $NFATAL; end line: ${END:-NONE}"

step "B9 copy-back: VM_FILES.sha256, final push, volume copy (runbook step 11)"
stop_bg
cp "$HOME/p2r_driver_console.txt" "$P/driver_console.txt"; save_log
dirs=(); for d in results/P2 results/logs deviations_pending; do [ -d "$d" ] && dirs+=("$d"); done
find "${dirs[@]}" -type f -print0 | sort -z | xargs -0 sha256sum > "$SYNC/VM_FILES.sha256"
info "VM_FILES.sha256: $(wc -l < "$SYNC/VM_FILES.sha256") files (${dirs[*]})"
to_volume
PUSHED=no
for i in 1 2 3 4; do
  push_once
  if on_origin; then PUSHED=yes; break; fi
  info "push not confirmed (attempt $i); retrying"; sleep $((i * 10))
done
[ "$PUSHED" = yes ] || die "the final push to $BRANCH did not reach GitHub (all files are on the volume p2r-vol, p2r_out/)"
info "branch $BRANCH on origin = $(git -C "$SYNC" rev-parse --short HEAD)"

step "B10 verification from a fresh clone of $BRANCH (runbook step 12)"
rm -rf "$V"
g clone -q --sparse --single-branch -b "$BRANCH" "$REPO_URL" "$V" || die "could not clone $BRANCH for verification"
git -C "$V" sparse-checkout set results/P2 results/P2smoke results/logs deviations_pending p2_syncdest
# shellcheck disable=SC2086
if python - "$V" $TEST_MODELS <<'EOF'
import json, sys
from pathlib import Path
v = Path(sys.argv[1]) / "p2_syncdest/_p2r_preflight"; ok = True
for n in ["hub_observed.json", "weights_observed.json", "weights_observed_at_start.json"]:
    f = v / n
    if not f.exists():
        print(f"preflight {n}: MISSING"); ok = False; continue
    d = json.loads(f.read_text())["differences"]
    print(f"preflight {n}: {'OK (no differences)' if not d else str(len(d)) + ' DIFFERENCES'}"); ok = ok and not d
for n in ["phaseA_done.json", "phaseB_started.json", "attention.json"]:
    print(f"preflight {n}: {'present' if (v / n).exists() else 'MISSING'}"); ok = ok and (v / n).exists()
for m in sys.argv[2:]:
    f = v / f"arch_test_{m.split('/')[-1]}.txt"
    print(f"preflight {f.name}: {'present' if f.exists() else 'MISSING'}"); ok = ok and f.exists()
print("PREFLIGHT FILES ON GITHUB:", "OK" if ok else "NOT OK"); sys.exit(0 if ok else 1)
EOF
then PRE=ok; else PRE=bad; fi
if python "$RUN/scripts/p2_verify_sync.py" "$V" | tee "$LOGDIR/verify.txt"; then VER=yes; else VER=no; fi
save_log; cp "$LOGDIR/verify.txt" "$P/verify_on_modal.txt"; push_once > /dev/null 2>&1; to_volume

trap - ERR
TOTAL_EL=$(el)
if [ "$DRV_EXIT" = 0 ] && [ "$NFATAL" = 0 ] && [ "$PRE" = ok ] && [ "$VER" = yes ] && [[ "$END" == *"finished after"* ]]; then
  banner "P2R SESSION COMPLETE after $TOTAL_EL of phase B (models run: $M)" "driver: $END" \
         "RESULTS SAFE ON GITHUB: YES (branch $BRANCH, verified from a fresh clone)" \
         "Send Claude a screenshot of this box and say: verify the P2R sync"
  exit 0
elif [ "$VER" = yes ] && [ "$PRE" = ok ]; then
  banner "P2R SESSION ENDED, NOT COMPLETE after $TOTAL_EL: driver exit $DRV_EXIT, FATAL lines $NFATAL" "driver end line: ${END:-NONE}" \
         "RESULTS SAFE ON GITHUB: YES (whatever ran is on branch $BRANCH, verified)" \
         "Do NOT start the run again. Send Claude a screenshot of this box."
  exit 1
else
  banner "P2R SESSION NOT CLEAN after $TOTAL_EL: driver exit $DRV_EXIT, FATAL lines $NFATAL, preflight $PRE, verify $VER" \
         "driver end line: ${END:-NONE}" \
         "RESULTS SAFE ON GITHUB: NO. A full copy is on the Modal volume p2r-vol (p2r_out/): do NOT delete it." \
         "Do NOT start the run again. Send Claude a screenshot of this box."
  exit 1
fi
