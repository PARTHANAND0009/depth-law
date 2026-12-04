#!/usr/bin/env bash
# HUMAN ONLY (asked for by the human 2026-12-04, before the P2R analysis). Installs the P2R session's deviation records
# in prereg/deviations/ on master, write-once:
#   D-P2-20261204T074417Z-1.md        verbatim from origin/p2r-gpu-session deviations_pending/ (driver record)
#   D-P2R-20261204T073848Z-modal.md   verbatim from origin/p2r-gpu-session p2_syncdest/_p2r_preflight/ (pushed before any download)
#   D-P2R-20261204-session-notes.md   from reports/pending_frozen_changes/P2R/ (Llama no-op, attempt 1, actual GPU/driver, cost)
# plus three prereg/INDEX.md lines and a HUMAN-AUTHORIZED ledger NOTE. The verbatim files are checked by git blob id.
# Not installed: D-P2R-bootstrap.md (VM path never used). Run from anywhere:  bash reports/pending_frozen_changes/P2R/APPLY_P2R_deviations.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
S=reports/pending_frozen_changes/P2R; BR=origin/p2r-gpu-session; D=prereg/deviations
A=$D/D-P2-20261204T074417Z-1.md; B=$D/D-P2R-20261204T073848Z-modal.md; C=$D/D-P2R-20261204-session-notes.md
for f in "$A" "$B" "$C"; do [ -e "$f" ] && { echo "REFUSED: $f already exists" >&2; exit 1; }; done
git diff --quiet HEAD -- prereg/INDEX.md || { echo "REFUSED: prereg/INDEX.md has uncommitted changes" >&2; exit 1; }
git ls-files --error-unmatch "$S/D-P2R-20261204-session-notes.md" > /dev/null && git diff --quiet HEAD -- "$S/D-P2R-20261204-session-notes.md" \
  || { echo "REFUSED: commit $S/D-P2R-20261204-session-notes.md first" >&2; exit 1; }
git fetch -q origin p2r-gpu-session
blob() { local b; b=$(git rev-parse "$BR:$1"); [ "$b" = "$2" ] || { echo "REFUSED: $1 on the branch is blob $b, expected $2" >&2; exit 1; }; }
blob deviations_pending/D-P2-20261204T074417Z-1.md f2c8428fc582c9930f2f8e08e6c51fb71fac238c
blob p2_syncdest/_p2r_preflight/D-P2R-20261204T073848Z-modal.md ab229e643e4b02f2e166c1300c4b9741c3882a62
chattr -i "$D" prereg/INDEX.md 2>/dev/null || true
git show "$BR:deviations_pending/D-P2-20261204T074417Z-1.md" > "$A"
git show "$BR:p2_syncdest/_p2r_preflight/D-P2R-20261204T073848Z-modal.md" > "$B"
cp "$S/D-P2R-20261204-session-notes.md" "$C"
[ "$(git hash-object "$A")" = f2c8428fc582c9930f2f8e08e6c51fb71fac238c ] && [ "$(git hash-object "$B")" = ab229e643e4b02f2e166c1300c4b9741c3882a62 ] \
  || { echo "REFUSED: installed copies differ from the branch" >&2; exit 1; }
{ echo "| $A | P2R session driver record: Llama-3.1-8B not run (offline access check; no-op per amendment section 3) | (on apply) |"
  echo "| $B | P2R deviation: session run on Modal instead of a rented VM (pushed before any download) | (on apply) |"
  echo "| $C | P2R notes: Llama not a P2R model, attempt 1 stopped at the tag push, actual GPU/driver, cost | (on apply) |"; } >> prereg/INDEX.md
python3 scripts/log_run.py --kind NOTE --tag "HUMAN-AUTHORIZED FROZEN CHANGE: install P2R session deviation records" --status ADMIN \
  --note "Human-asked install before the P2R analysis: D-P2-20261204T074417Z-1.md and D-P2R-20261204T073848Z-modal.md verbatim from branch p2r-gpu-session (blob ids checked), D-P2R-20261204-session-notes.md, three INDEX lines. D-P2R-bootstrap.md not installed (VM never used)." \
  --file "$A" --file "$B" --file "$C" --file prereg/INDEX.md
git add "$A" "$B" "$C" prereg/INDEX.md results/ledger.jsonl
DEPTHLAW_FROZEN_OVERRIDE=1 git commit -m "human: install P2R deviations (Llama-3.1-8B not run: offline no-op; session on Modal; session notes)" -- \
  "$A" "$B" "$C" prereg/INDEX.md results/ledger.jsonl
bash scripts/install_guard.sh
echo "installed: $(git rev-parse --short HEAD); push with: git push origin master"
