#!/usr/bin/env bash
# HUMAN ONLY. Installs the P2R analysis-environment deviation record (stats-reviewer P2R finding 1) in prereg/deviations/,
# write-once, plus one prereg/INDEX.md line and a HUMAN-AUTHORIZED ledger NOTE. Run from anywhere:
#   bash reports/pending_frozen_changes/P2R/APPLY_P2R_analysis_env.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
S=reports/pending_frozen_changes/P2R/D-P2R-20261204-analysis-env.md; D=prereg/deviations/D-P2R-20261204-analysis-env.md
[ -e "$D" ] && { echo "REFUSED: $D already exists" >&2; exit 1; }
git diff --quiet HEAD -- prereg/INDEX.md || { echo "REFUSED: prereg/INDEX.md has uncommitted changes" >&2; exit 1; }
git ls-files --error-unmatch "$S" > /dev/null && git diff --quiet HEAD -- "$S" || { echo "REFUSED: commit $S first" >&2; exit 1; }
[ "$(sha256sum reports/p2r/INC-20261204-gating-memoryerror.md | cut -d' ' -f1)" = 9984096011fdf2900ab7dc04f71f58ff36b4be78f8094425ca200ad34a97184b ] \
  || { echo "REFUSED: the incident record changed since the deviation cites it" >&2; exit 1; }
chattr -i prereg/deviations prereg/INDEX.md 2>/dev/null || true
cp "$S" "$D"
echo "| $D | P2R analysis environment: MALLOC_ARENA_MAX=2 (gating attempt 2 on), ARROW_DEFAULT_MEMORY_POOL=system (sets from new226 on); no preregistered item changed | (on apply) |" >> prereg/INDEX.md
python3 scripts/log_run.py --kind NOTE --tag "HUMAN-AUTHORIZED FROZEN CHANGE: install P2R analysis-environment deviation record" --status ADMIN \
  --note "Human install of D-P2R-20261204-analysis-env.md (stats-reviewer P2R finding 1) and one INDEX line." \
  --file "$D" --file prereg/INDEX.md
git add "$D" prereg/INDEX.md results/ledger.jsonl
DEPTHLAW_FROZEN_OVERRIDE=1 git commit -m "human: install P2R analysis-environment deviation record" -- "$D" prereg/INDEX.md results/ledger.jsonl
bash scripts/install_guard.sh
echo "installed: $(git rev-parse --short HEAD); push with: git push origin master"
