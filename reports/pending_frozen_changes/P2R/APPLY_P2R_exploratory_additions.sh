#!/usr/bin/env bash
# HUMAN ONLY. Installs the deviation record for the EXPLORATORY P2R paper text (object-controlled fact share, its
# answer-identity shares, the H3 agreement interval, appendix deviation entries; human decision 2026-12-05) in
# prereg/deviations/, write-once, plus one prereg/INDEX.md line and a HUMAN-AUTHORIZED ledger NOTE.
# Run AFTER APPLY_P2R_S_caveat.sh (it refuses otherwise). Run from anywhere:
#   bash reports/pending_frozen_changes/P2R/APPLY_P2R_exploratory_additions.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
S=reports/pending_frozen_changes/P2R/D-P2R-20261205-exploratory-additions.md
D=prereg/deviations/D-P2R-20261205-exploratory-additions.md
[ -e prereg/deviations/D-P2R-20261204-S-caveat.md ] \
  || { echo "REFUSED: install the S-caveat deviation first (APPLY_P2R_S_caveat.sh)" >&2; exit 1; }
[ -e "$D" ] && { echo "REFUSED: $D already exists" >&2; exit 1; }
git diff --quiet HEAD -- prereg/INDEX.md || { echo "REFUSED: prereg/INDEX.md has uncommitted changes" >&2; exit 1; }
git ls-files --error-unmatch "$S" > /dev/null && git diff --quiet HEAD -- "$S" || { echo "REFUSED: commit $S first" >&2; exit 1; }
chattr -i prereg/deviations prereg/INDEX.md 2>/dev/null || true
cp "$S" "$D"
echo "| $D | EXPLORATORY P2R paper text (object-controlled fact share and answer-identity shares at L3; H3 agreement interval and deviation entries in the appendix); deviation from amendment 5(c) 'Nothing else'; no abstract clause; outcome unchanged (R1) | (on apply) |" >> prereg/INDEX.md
python3 scripts/log_run.py --kind NOTE --tag "HUMAN-AUTHORIZED FROZEN CHANGE: install P2R exploratory-additions deviation record" --status ADMIN \
  --note "Human install of D-P2R-20261205-exploratory-additions.md (human decision 2026-12-05) and one INDEX line." \
  --file "$D" --file prereg/INDEX.md
git add "$D" prereg/INDEX.md results/ledger.jsonl
DEPTHLAW_FROZEN_OVERRIDE=1 git commit -m "human: install P2R exploratory-additions deviation record" -- "$D" prereg/INDEX.md results/ledger.jsonl
bash scripts/install_guard.sh
echo "installed: $(git rev-parse --short HEAD); push with: git push origin master"
