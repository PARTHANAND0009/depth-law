# D-P2R-20261204-session-notes (written by Claude after the session, from logs only; installed by the human)

Notes to the two deviation records of the P2R GPU session. Those two records are installed verbatim, as written
during the session:

- `D-P2R-20261204T073848Z-modal.md`: the move to Modal. Phase A pushed it to branch `p2r-gpu-session` at
  2026-12-04T07:39:03Z (commit 9acf149), before any model weights were downloaded.
- `D-P2-20261204T074417Z-1.md`: written by the frozen driver at 07:44:30Z.

## Llama-3.1-8B "not run" (D-P2-20261204T074417Z-1)
- **Not a P2R model.** Llama-3.1-8B is not a P2R model. The amendment (section 1) names the two P2R models:
  Gemma-2-9B and Mistral-7B-v0.1. Llama-3.1-8B was neither required nor optional for this session.
- **Llama data comes from P2.** Its data are the P2 run `P2-Llama-3.1-8B-ff119ca-20261124T164743Z` (P2 session
  20261124T162942Z, complete, 3 carriers). That run enters only the preregistered four-family summary (amendment
  section 5(b)).
- **Why the record was written.** The frozen driver always checks Hugging Face access to Llama-3.1-8B. The session
  runs it with `HF_HUB_OFFLINE=1` (runbook step 10), so the check cannot succeed, and the driver writes this record.
  The failure was caused by offline mode, not by gated or refused access.
- **The amendment foresaw this.** Section 3 of the amendment says: "Offline, its Llama access check fails and writes
  a "Llama-3.1-8B not run" deviation; that and any other Llama-specific deviation from a P2R session refers to no
  P2R model and is a no-op."
- **Effect:** none on what was measured or analysed.

## What happened that the Modal record does not show
- **Attempt 1 (phase A started 2026-12-04T07:33:35Z) stopped at its first write to GitHub.** Pushing tag
  `prereg-P2R` returned 403 because the GitHub token had no write access. Claude then checked origin: neither the
  tag nor the branch `p2r-gpu-session` existed. Nothing had been downloaded, no GPU had started, and nothing was
  measured. The human made a new token and started attempt 2.
- **Attempt 2: phase A ran from 07:38:48Z to 07:42:27Z.** The tag was created at
  005767724aa9012d1483c41ee122a715a6566cea.
- **Attempt 2: phase B started at 07:42:36Z.**
  - GPU: NVIDIA RTX PRO 6000 Blackwell Server Edition, the same GPU name as P2. NVIDIA driver 620.70.06 (P2:
    595.91.07; the Modal documentation said 610.57.04). Modal region us-central.
  - Hard stop 88 min; the driver's minute budget was 75.
  - Pilot projection: 52.3 min with 3 carriers against 73 min remaining, so no fallback was used.
  - Both models are complete with 3 carriers: Gemma-2-9B from 07:46:21Z, Mistral-7B-v0.1 from 08:09:47Z.
  - The driver finished after 41 min, with no FATAL line.
- **Verification by Claude, off Modal, on branch head dd0f575:**
  - `scripts/p2_verify_sync.py`: all 705 files listed are present with the same sha256; SAFE YES.
  - `hub_observed`, `weights_observed` and `weights_observed_at_start` have 0 differences.
  - Patching tests: 3 passed for each model.
  - Gemma-2 attention implementation: `eager`.
  - Ledger NOTE: "P2R GPU session recorded".
- **Cost:** Modal credits went from USD 30.00 to USD 27.00, as reported by the human. This includes both attempts
  and the image build, and is under the USD 7.00 cap (INR 700).

## Not installed
`reports/pending_frozen_changes/P2R/D-P2R-bootstrap.md` was not installed. It describes the VM bootstrap, which was
never used.
