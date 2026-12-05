#!/usr/bin/env bash
# HUMAN ONLY. Installs the deviation record for the P2R layout change (table rows moved to the appendix and P2R text
# trimmed for the page limit; human decision 2026-12-05, GO G6) in prereg/deviations/, write-once, plus one
# prereg/INDEX.md line and a HUMAN-AUTHORIZED ledger NOTE.
# Run AFTER APPLY_P2R_exploratory_additions.sh (it refuses otherwise). Run from anywhere:
#   bash reports/pending_frozen_changes/P2R/APPLY_P2R_layout.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
S=reports/pending_frozen_changes/P2R/D-P2R-20261205-layout.md
D=prereg/deviations/D-P2R-20261205-layout.md
[ -e prereg/deviations/D-P2R-20261205-exploratory-additions.md ] \
  || { echo "REFUSED: install the exploratory-additions deviation first" >&2; exit 1; }
[ -e "$D" ] && { echo "REFUSED: $D already exists" >&2; exit 1; }
git diff --quiet HEAD -- prereg/INDEX.md || { echo "REFUSED: prereg/INDEX.md has uncommitted changes" >&2; exit 1; }
git ls-files --error-unmatch "$S" > /dev/null && git diff --quiet HEAD -- "$S" || { echo "REFUSED: commit $S first" >&2; exit 1; }
chattr -i prereg/deviations prereg/INDEX.md 2>/dev/null || true
cp "$S" "$D"
echo "| $D | P2R layout: D4, method-of-moments, null-test and G-ceiling rows moved from the L3 table to the appendix; two P2R sentences trimmed; deviation from amendment 5(c)/(d) placement; outcome unchanged (R1) | (on apply) |" >> prereg/INDEX.md
python3 scripts/log_run.py --kind NOTE --tag "HUMAN-AUTHORIZED FROZEN CHANGE: install P2R layout deviation record" --status ADMIN \
  --note "Human install of D-P2R-20261205-layout.md (human decision 2026-12-05, GO G6) and one INDEX line." \
  --file "$D" --file prereg/INDEX.md
git add "$D" prereg/INDEX.md results/ledger.jsonl
DEPTHLAW_FROZEN_OVERRIDE=1 git commit -m "human: install P2R layout deviation record" -- "$D" prereg/INDEX.md results/ledger.jsonl
bash scripts/install_guard.sh || echo "note: install_guard did not finish (chattr is Linux-only); the commit above is made"
echo "installed: $(git rev-parse --short HEAD); push with: git push origin master"
