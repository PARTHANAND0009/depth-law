#!/usr/bin/env bash
# HUMAN ONLY. Installs the deviation record for the submission appendix additions (Gemma-2/Mistral citations and
# licences, content statement, compute and software paragraph; human decision 2026-12-05) in prereg/deviations/,
# write-once, plus one prereg/INDEX.md line and a HUMAN-AUTHORIZED ledger NOTE.
# Run AFTER the layout deviation is installed (it refuses otherwise). Run from anywhere:
#   bash reports/pending_frozen_changes/P2R_submission/APPLY_P2R_submission_appendix.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
S=reports/pending_frozen_changes/P2R_submission/D-P2R-20261205-submission-appendix.md
D=prereg/deviations/D-P2R-20261205-submission-appendix.md
[ -e prereg/deviations/D-P2R-20261205-layout.md ] \
  || { echo "REFUSED: install the layout deviation first" >&2; exit 1; }
[ -e "$D" ] && { echo "REFUSED: $D already exists" >&2; exit 1; }
git diff --quiet HEAD -- prereg/INDEX.md || { echo "REFUSED: prereg/INDEX.md has uncommitted changes" >&2; exit 1; }
git ls-files --error-unmatch "$S" > /dev/null && git diff --quiet HEAD -- "$S" || { echo "REFUSED: commit $S first" >&2; exit 1; }
chattr -i prereg/deviations prereg/INDEX.md 2>/dev/null || true
cp "$S" "$D"
echo "| $D | Submission appendix additions: Gemma-2/Mistral-7B citations and licences, content statement, compute and software paragraph; deviation from amendment 5(c) appendix scope; outcome unchanged (R1) | (on apply) |" >> prereg/INDEX.md
python3 scripts/log_run.py --kind NOTE --tag "HUMAN-AUTHORIZED FROZEN CHANGE: install submission appendix deviation record" --status ADMIN \
  --note "Human install of D-P2R-20261205-submission-appendix.md (human decision 2026-12-05) and one INDEX line." \
  --file "$D" --file prereg/INDEX.md
git add "$D" prereg/INDEX.md results/ledger.jsonl
DEPTHLAW_FROZEN_OVERRIDE=1 git commit -m "human: install submission appendix deviation record" -- "$D" prereg/INDEX.md results/ledger.jsonl
bash scripts/install_guard.sh || echo "note: install_guard did not finish (chattr is Linux-only); the commit above is made"
echo "installed: $(git rev-parse --short HEAD); push with: git push origin master"
