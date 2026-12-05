#!/usr/bin/env bash
# HUMAN ONLY. Adds the P2R preregistered quantities (amendment A_P2R_new_families, tag prereg-P2R; 149 macros) to
# the required-macros list. Inserts P2R_required_block.py.txt (this folder) into scripts/gen_required_macros.py
# just before the line `names = [r[0] for r in rows]`, updates the .md description, runs the generator, checks the
# paper, writes a HUMAN-AUTHORIZED ledger NOTE and commits with the override. Additive only: every existing entry
# is kept unchanged and in order.
# Preconditions (it refuses otherwise):
#   - the G6 make_numbers.py / make_tables.py / paper edits are committed and paper/numbers.tex already defines
#     every P2R macro (Claude does this after GO G6, through scripts/log_run.py);
#   - the S-caveat and exploratory-additions deviation records are installed.
# Run from anywhere:  bash reports/pending_frozen_changes/P2R_G6/APPLY_P2R_required_macros.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
B=reports/pending_frozen_changes/P2R_G6/P2R_required_block.py.txt
G=scripts/gen_required_macros.py
J=config/required_macros.json; MD=config/required_macros.md
for d in D-P2R-20261204-analysis-env D-P2R-20261204-S-caveat D-P2R-20261205-exploratory-additions D-P2R-20261205-layout; do
  [ -e "prereg/deviations/$d.md" ] || { echo "REFUSED: install prereg/deviations/$d.md first" >&2; exit 1; }
done
git ls-files --error-unmatch "$B" > /dev/null && git diff --quiet HEAD -- "$B" || { echo "REFUSED: commit $B first" >&2; exit 1; }
git diff --quiet HEAD -- "$G" "$J" "$MD" paper/numbers.tex scripts/make_numbers.py \
  || { echo "REFUSED: uncommitted changes in generator, config or numbers" >&2; exit 1; }
grep -q '^# P2R ' "$G" && { echo "REFUSED: $G already has a P2R block" >&2; exit 1; }
[ "$(grep -c '^names = \[r\[0\] for r in rows\]$' "$G")" = 1 ] || { echo "REFUSED: anchor line not found exactly once" >&2; exit 1; }
grep -q 'newcommand{\\prCell}' paper/numbers.tex || { echo "REFUSED: paper/numbers.tex has no P2R macros yet" >&2; exit 1; }
BEFORE=$(wc -l < "$J")
chattr -i "$G" "$J" "$MD" 2>/dev/null || true
# python3 -S: skip site packages, so the runtime write guard (.pth) is not loaded for this human-only write, as in
# guard_2026-11-25/APPLY_guard.sh. Both steps use only the standard library.
python3 -S - "$G" "$B" <<'EOF'
import sys, pathlib
g, b = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).read_text()
t = g.read_text()
anchor = "names = [r[0] for r in rows]\n"
old = "One LaTeX macro per preregistered test and statistic in `prereg/HR_revised.md` (frozen 7725c5b). "
new = ("One LaTeX macro per preregistered test and statistic in `prereg/HR_revised.md` (frozen 7725c5b), "
       "`prereg/P2_prompt_vs_fact.md` (tag prereg-P2) and `prereg/amendments/A_P2R_new_families.md` (tag prereg-P2R). ")
assert t.count(anchor) == 1 and t.count(old) == 1
t = t.replace(anchor, b.rstrip("\n") + "\n" + anchor).replace(old, new)
g.write_text(t)
EOF
python3 -S "$G"
python3 scripts/check_numbers.py
echo "required macros: lines $BEFORE -> $(wc -l < "$J")"
python3 scripts/log_run.py --kind NOTE --tag "HUMAN-AUTHORIZED FROZEN CHANGE: add P2R required macros" --status ADMIN \
  --note "Human install at G6: P2R block (149 macros, amendment A_P2R_new_families sections 3, 5(a)-(d)) added to the required-macros generator; additive only; EXPLORATORY macros (explPr*) not required." \
  --file "$G" --file "$J" --file "$MD"
git add "$G" "$J" "$MD" results/ledger.jsonl
DEPTHLAW_FROZEN_OVERRIDE=1 git commit -m "human: add P2R required macros (G6)" -- "$G" "$J" "$MD" results/ledger.jsonl
bash scripts/install_guard.sh || echo "note: install_guard did not finish (chattr is Linux-only); the commit above is made"
echo "installed: $(git rev-parse --short HEAD); push with: git push origin master"
