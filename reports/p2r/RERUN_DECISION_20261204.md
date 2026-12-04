# P2R rerun decision (amendment A_P2R_new_families, section 4): NO SECOND SESSION

**Decision (human, GO message of 2026-12-04):** "record the no-rerun decision". There will be no second P2R
session. Recorded by Claude from the session logs only. No chunk and no analysis output was read.

**Session:** Modal, 2026-12-04, driver start 07:44:17Z. Merged to master at 29089f8 from branch
`p2r-gpu-session` dd0f575.

**Evidence (logs, manifests' done-check lines, preflight files):**

| Model | Patching tests (`_p2r_preflight/arch_test_*.txt`) | Driver done-check (`results/logs/p2_gpu_run_20261204T074417Z.log`) | Run dir |
|---|---|---|---|
| google/gemma-2-9b | 3 passed, 8 deselected | ok=True, completeness='complete', carriers_run=3 of 3 | `results/P2/P2-gemma-2-9b-0057677-20261204T074433Z` |
| mistralai/Mistral-7B-v0.1 | 3 passed, 8 deselected | ok=True, completeness='complete', carriers_run=3 of 3 | `results/P2/P2-Mistral-7B-v0.1-0057677-20261204T080950Z` |

- **Provenance files:** `p2_syncdest/_p2r_preflight/hub_observed.json`, `weights_observed.json` and
  `weights_observed_at_start.json` are present, and each has `differences = []`. Under runbook section D, both
  models are therefore passed to the analysis with their run dirs, not as `=none`.
- **Driver log:**
  - pilot projection C3 52.3 min against 73 min remaining, so no fallback was used;
  - "finished after 41 min of 75; deviations pending: 1";
  - no FATAL line.
- **The one deviation:** `D-P2-20261204T074417Z-1` (Llama-3.1-8B, offline access check). It concerns no P2R model and
  is a no-op under amendment section 3. It is installed in the frozen deviations folder at 4f3e753.
- **Rerun eligibility (section 4):** a rerun is allowed only for a model that is MISSING (incomplete) or MISSING (not
  run). Neither P2R model is in either state. No model needs a rerun.

**Consequence:** all P2R sessions have ended. With this decision committed, the single gating call
(`p2r_analysis.py --set correct`) may run once. Right before it, `check-cache --only-present` must print OK through
the ledger.
