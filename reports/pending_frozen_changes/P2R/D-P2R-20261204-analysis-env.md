# D-P2R-20261204-analysis-env: environment settings of the P2R CPU analysis (written by Claude; installed by the human)

**Status:** operational deviation. No preregistered item changed. The stats-reviewer (`reports/gates/P2R/stats-reviewer.md`,
finding 1) found the repeat attempt allowed by amendment section 4, and recommended a write-once record because the
gating call ran in a different environment from P2.

**What differed from the P2 analysis environment.** Two environment variables were set by `scripts/run_p2r_sectionD.sh`
(sha256 ac472cee00fe6fc51e89639d805b6950e8e18f9025b98265a14d1ea1b11ba9b6):
1. **`MALLOC_ARENA_MAX=2`** (glibc).
   - Applies to: gating call attempt 2, every sensitivity set, the summary and the refit.
   - Why: gating call attempt 1 (2026-12-04T13:17:16Z) died with `MemoryError` while importing torch under the
     standing cap `prlimit --as=1800000000`. It wrote and printed no result.
2. **`ARROW_DEFAULT_MEMORY_POOL=system`** (pyarrow).
   - Applies to: the sensitivity sets from 14:32:56Z on, the summary and the refit. It does not apply to the gating
     call.
   - Why: set `new226` died with `ArrowMemoryError` in the frozen `load_model`, before any output.

**Unchanged:**
- code: the ledger input hashes of `p2r_analysis.py` and `p2_analysis.py` are identical for both attempts;
- inputs, seed 20261121, arguments, models, nc, n_boot, n_null;
- the memory cap.

**Evidence that results are unaffected** (ledger, EXPLORATORY):
- The frozen P2 gating call was re-run on P2's own data with `MALLOC_ARENA_MAX=2`. Its outputs are in
  `results/P2Rexpl/EXPLORATORY_p2_repro_mallocfix/`.
  - All 8 R fit files are byte-identical to P2's.
  - `p2_results.json` / `p2_decision.json` differ in 67 / 4 float values, all in the Python MoM fields, with maximum
    relative difference 2.51e-15.
  - No decision flag differs (`jdiff_vs_pinned_P2.txt`, sha256
    b130fc5c470a569d9bc47a6698ccfba809d090fbebf5099ace2ea92785156d1d).
- The `ARROW_DEFAULT_MEMORY_POOL` setting was not tested separately. It touches only non-gating sets.

**Authorization:**
- The human answered "Run attempt 2 (Recommended)" on 2026-12-04 (ledger NOTE "P2R gating call attempt 2 authorized
  by the human (2026-12-04)").
- Attempt 2 (13:54:29–14:31:41Z, exit 0) is the only attempt that wrote `p2_decision.json`, and it is the one that
  counts.

**Other interruption:** a container restart at about 17:52Z killed set `tcov` (non-gating). Its partial files were set
aside unread and the set was re-run.

**Full record:** `reports/p2r/INC-20261204-gating-memoryerror.md` (sha256
9984096011fdf2900ab7dc04f71f58ff36b4be78f8094425ca200ad34a97184b at the time of writing).

**Effect on the outcome:** none (stats-reviewer finding 1; replicator checks 1–7 CONFIRMED).
