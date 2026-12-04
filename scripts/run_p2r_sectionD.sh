#!/usr/bin/env bash
# P2R runbook section D (human GO 2026-12-04), CPU, one job at a time, every step through scripts/log_run.py
# (nice -n 10, prlimit --as=1800000000). Order (amendment A_P2R_new_families section 4, runbook section D):
#   1. check-cache --only-present on the local tokenizer cache (default HF_HOME); must exit 0
#   2. the single gating call: p2r_analysis.py --set correct  (stops here if p2_decision.json is not written)
#   3. non-gating sensitivity sets with --primary (h4 is EXPLORATORY, as in P2)
#   4. four-family summary: p2r_combine.py
#   5. EXPLORATORY answer-identity refit (analysis/g5/g5_expl_object.R, unchanged); output name carries EXPLORATORY
# Preconditions checked: rerun decision committed; S5 not running; gating output dir does not exist yet.
# Attempt 1 of the gating call (2026-12-04T13:17Z) died with MemoryError while importing transformers/torch, before any
# output (reports/p2r/INC-20261204-gating-memoryerror.md). Environment only, no code/input/seed change: glibc malloc
# arenas capped at 2 (MALLOC_ARENA_MAX), which reduces reserved address space under the standing --as cap. A repeat
# attempt (amendment section 4) needs an empty $O/correct, i.e. the earlier attempt wrote nothing.
set -Eeuo pipefail
cd "$(dirname "$0")/.."
unset HF_HOME
export MALLOC_ARENA_MAX=2
# Set new226 (after the gating call had finished) died with pyarrow ArrowMemoryError in the frozen load_model, before
# any output: pyarrow's default mimalloc pool reserves large address ranges. Environment only: pyarrow allocates
# through glibc malloc instead (no value changes). Sets not finished are re-run; finished ones are skipped.
export ARROW_DEFAULT_MEMORY_POOL=system
PY=.venv/bin/python; L="python3 scripts/log_run.py"
G=results/P2/P2-gemma-2-9b-0057677-20261204T074433Z
M=results/P2/P2-Mistral-7B-v0.1-0057677-20261204T080950Z
RUNS=(google/gemma-2-9b=$G mistralai/Mistral-7B-v0.1=$M)
O=results/P2Ranalysis
ts() { date -u +%Y-%m-%dT%H:%M:%SZ; }
git ls-files --error-unmatch reports/p2r/RERUN_DECISION_20261204.md > /dev/null || { echo "REFUSED: rerun decision not committed" >&2; exit 1; }
pgrep -f run_s5_cpu.sh > /dev/null && { echo "REFUSED: S5 is running (one heavy job at a time)" >&2; exit 1; }
mkdir -p $O results/P2Rexpl

if [[ ! -f $O/correct/p2_decision.json ]]; then
  if [[ -e $O/correct ]]; then
    [[ -z "$(ls -A $O/correct)" ]] || { echo "REFUSED: $O/correct holds files from an earlier attempt without p2_decision.json; inspect first (section 4)" >&2; exit 1; }
    echo "[$(ts)] earlier gating attempt wrote nothing (empty $O/correct): repeat attempt with identical code, inputs and seed (amendment section 4)"
    mv $O/correct.time $O/correct.failed_$(date -u +%Y%m%dT%H%M%SZ).time 2>/dev/null || true
  fi
  echo "[$(ts)] 1. check-cache --only-present"
  $L --tag "P2R check-cache --only-present on the local tokenizer cache, right before the gating call (amendment section 4)" \
     --status CONFIRMATORY --seed 0 --in materials/p2r_weights_pinned.json --out results/P2R/cachecheck_pregating.json -- \
     $PY analysis/p2r/p2r_weights_check.py check-cache materials/p2r_weights_pinned.json results/P2R/cachecheck_pregating.json --only-present
  echo "[$(ts)] 2. gating call (single)"
  $L --tag "P2R analysis: set correct (THE single gating call)" --status CONFIRMATORY --seed 20261121 \
     --in $G/manifest.json --in $M/manifest.json --in analysis/p2r/p2r_analysis.py --in analysis/p2/p2_analysis.py \
     --out $O/correct/p2_results.json --out $O/correct/p2_decision.json -- \
     /usr/bin/time -v -o $O/correct.time $PY analysis/p2r/p2r_analysis.py $O/correct --runs "${RUNS[@]}" \
     --set correct --n-boot 1000 --n-perm 1000 --cores 3
  [[ -f $O/correct/p2_decision.json ]] || { echo "[$(ts)] gating call wrote no p2_decision.json; STOP" >&2; exit 1; }
fi
echo "[$(ts)] gating done: $O/correct/p2_decision.json"

for S in new226 all all10 nomanufacturer tcov lofo h4; do
  [[ -f $O/$S/p2_results.json ]] && { echo "[$(ts)] SKIP set $S (done)"; continue; }
  if [[ $S == h4 ]]; then TAG="EXPLORATORY P2R analysis: set h4 (H4)"; ST=EXPLORATORY
  else TAG="P2R analysis: set $S (non-gating sensitivity)"; ST=CONFIRMATORY; fi
  echo "[$(ts)] 3. set $S"
  $L --tag "$TAG" --status $ST --seed 20261121 --in $G/manifest.json --in $M/manifest.json \
     --in $O/correct/p2_results.json --out $O/$S/p2_results.json -- \
     /usr/bin/time -v -o $O/$S.time $PY analysis/p2r/p2r_analysis.py $O/$S --runs "${RUNS[@]}" \
     --set $S --n-boot 1000 --n-perm 1000 --cores 3 --primary $O/correct
done

echo "[$(ts)] 4. four-family summary"
$L --tag "P2R four-family summary (p2r_combine.py; amendment section 5(b); not independent)" --status CONFIRMATORY --seed 0 \
   --in results/P2analysis/correct/p2_results.json --in results/P2analysis/correct/p2_decision.json \
   --in $O/correct/p2_results.json --in $O/correct/p2_decision.json --out $O/four_family_summary.json -- \
   $PY analysis/p2r/p2r_combine.py results/P2analysis/correct $O/correct $O/four_family_summary.json

echo "[$(ts)] 5. EXPLORATORY answer-identity refit"
GL=$O/correct/long_gemma-2-9b_correct.csv; ML=$O/correct/long_Mistral-7B-v0.1_correct.csv
ARGS=(); for x in "$GL=Gemma" "$ML=Mistral"; do [[ -f ${x%=*} ]] && ARGS+=("$x"); done
if [[ ${#ARGS[@]} -eq 0 ]]; then echo "[$(ts)] refit: no long csv for an included model; MISSING"; else
  $L --tag "EXPLORATORY P2R answer-identity refit (g5_expl_object.R unchanged; amendment section 6; preplanned EXPLORATORY)" \
     --status EXPLORATORY --seed 0 --in analysis/g5/g5_expl_object.R $(printf -- '--in %s ' "${ARGS[@]%=*}") \
     --out results/P2Rexpl/EXPLORATORY_p2r_object.json -- \
     Rscript analysis/g5/g5_expl_object.R results/P2Rexpl/EXPLORATORY_p2r_object.json "${ARGS[@]}"
fi
echo "[$(ts)] P2R SECTION D DONE"
