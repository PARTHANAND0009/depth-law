#!/usr/bin/env bash
# HUMAN ONLY. Installs the deviation record for the answer-identity caveat in the P2R abstract sentence S
# (human decision 2026-12-04) in prereg/deviations/, write-once, plus one prereg/INDEX.md line and a
# HUMAN-AUTHORIZED ledger NOTE. Run AFTER APPLY_P2R_analysis_env.sh (it refuses otherwise). Run from anywhere:
#   bash reports/pending_frozen_changes/P2R/APPLY_P2R_S_caveat.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
S=reports/pending_frozen_changes/P2R/D-P2R-20261204-S-caveat.md; D=prereg/deviations/D-P2R-20261204-S-caveat.md
[ -e prereg/deviations/D-P2R-20261204-analysis-env.md ] \
  || { echo "REFUSED: install the analysis-env deviation first (APPLY_P2R_analysis_env.sh)" >&2; exit 1; }
[ -e "$D" ] && { echo "REFUSED: $D already exists" >&2; exit 1; }
git diff --quiet HEAD -- prereg/INDEX.md || { echo "REFUSED: prereg/INDEX.md has uncommitted changes" >&2; exit 1; }
git ls-files --error-unmatch "$S" > /dev/null && git diff --quiet HEAD -- "$S" || { echo "REFUSED: commit $S first" >&2; exit 1; }
chattr -i prereg/deviations prereg/INDEX.md 2>/dev/null || true
cp "$S" "$D"
echo "| $D | P2R abstract sentence S (cell R1) carries 'which includes answer-token identity', as Lg does; deviation from amendment 5(c), written after the gating outputs; outcome unchanged (R1) | (on apply) |" >> prereg/INDEX.md
python3 scripts/log_run.py --kind NOTE --tag "HUMAN-AUTHORIZED FROZEN CHANGE: install P2R S-caveat deviation record" --status ADMIN \
  --note "Human install of D-P2R-20261204-S-caveat.md (skeptic P2R findings 1-2; human decision 2026-12-04) and one INDEX line." \
  --file "$D" --file prereg/INDEX.md
git add "$D" prereg/INDEX.md results/ledger.jsonl
DEPTHLAW_FROZEN_OVERRIDE=1 git commit -m "human: install P2R S-caveat deviation record" -- "$D" prereg/INDEX.md results/ledger.jsonl
bash scripts/install_guard.sh
echo "installed: $(git rev-parse --short HEAD); push with: git push origin master"
