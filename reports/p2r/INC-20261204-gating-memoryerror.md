# INC-20261204: P2R gating call, attempt 1 died with MemoryError before any output

**What happened.**
- The section D runner (`scripts/run_p2r_sectionD.sh` at f3adfde) first ran `check-cache --only-present`. It printed
  "OK (9 files compared)" (`results/P2R/cachecheck_pregating.json`, ledger).
- It then started the gating call at 2026-12-04T13:17:16Z (ledger tag "P2R analysis: set correct (THE single gating
  call)", exit 1, peak RSS 436268 kB).
- The process died after 4.76 s, at `from transformers import AutoTokenizer` (frozen `p2_analysis.py` line 331).
  Importing torch raised `MemoryError` under the standing address-space cap (`prlimit --as=1800000000`).
- Runner log: `results/logs/p2r_sectionD_20261204T131716Z.out`.

**What was and was not seen.**
- `results/P2Ranalysis/correct/` is empty. No file was written and nothing was printed except the traceback.
- Before the crash, the frozen code had run only its inclusion checks (`run_identity`, `completeness`, `min_data`) in
  memory. No result of those checks was output.
- No P2R result has been seen.

**Cause (diagnostics in the ledger, each tagged "EXPLORATORY diagnostic, not an analysis"; no P2R data read).**
1. **Import alone works.** Importing torch 2.15.0+cpu and transformers 5.22.1 under the cap succeeds (peak RSS
   254012 kB). The container has 4 CPUs.
2. **The crash reproduces on P2 data, under the default environment.** A probe ran the same pre-tokenizer steps
   (`completeness` and `min_data`) on the two P2 run dirs analysed in P2 (Llama-3.1-8B, OLMo-2-1124-7B). It reached
   VmSize 1256868 kB, and then the transformers import raised `MemoryError`. So the cause is this environment's
   address-space reservation (glibc malloc arenas per thread), not the P2R inputs.
3. **The fix works on the probe.** With `MALLOC_ARENA_MAX=2`, the same probe reached VmSize 929300 kB before the
   import, the import succeeded, and VmSize after it was 1462720 kB.

**Fix (environment only).**
- `MALLOC_ARENA_MAX=2` is exported by the runner.
- It caps the number of glibc allocation arenas. It changes no code, input, seed, cap, or any computed value.
- The standing cap is unchanged.

**Reproduction check.** The frozen P2 gating call was re-run on P2's own five runs, with `MALLOC_ARENA_MAX=2` and
identical arguments, into a scratch directory (EXPLORATORY ledger entry). Its `p2_results.json` and
`p2_decision.json` are to be compared byte for byte with the pinned P2 files (`5df75c9f…77557e4`,
`b012b886…6f8db4`).

Result: **NOT byte-identical; every difference is at floating-point rounding level.**
- **Run** (ledger "EXPLORATORY reproduction check…", 13:19:42–13:52:32Z): exit 0, peak RSS 724012 kB, within the cap.
- **Scratch sha256:** `p2_results.json` b99b1290…6a52b and `p2_decision.json` 00eeec31…e88e, against the pinned
  5df75c9f…77557e4 and b012b886…6f8db4.
- **Structural diff (scratch script `jdiff.py`):**
  - `p2_results.json`: 67 differences. `p2_decision.json`: 4 differences.
  - All are float values under `mom` (the Python method-of-moments direction check), with a maximum relative
    difference of 2.51e-15.
  - No other field differs, and no boolean or decision flag differs.
- **R fit files:** all 8 (`fit_{Llama-3.1-8B,OLMo-2-1124-7B}_correct_D{1..4}.json`: REML, bootstrap intervals, null)
  are byte-identical to P2's.
- **Likely cause:** summation order in numpy reductions in this environment (4 CPUs, current numpy/BLAS build).
  Capping malloc arenas does not change arithmetic. This cannot be confirmed by running without the setting, because
  that run crashes.

Claude had said it would stop if the files were not byte-identical, so it stopped here and asked the human before
attempt 2.

**Attempt 2.**
- Amendment section 4: "If the gating call ends without writing `p2_decision.json` (a crash or a kill, e.g. at the
  memory cap), it is run again with identical code, inputs and seed; every attempt is logged in the ledger, and only
  an attempt that wrote `p2_decision.json` counts."
- Attempt 2 uses identical code, inputs and seed, and the same cap. It re-runs `check-cache --only-present` right
  before the call.

## Follow-up: attempt 2 and set new226
- **Attempt 2 of the gating call** ran 13:54:29–14:31:41Z and exited 0, writing `p2_decision.json` (ledger "P2R
  analysis: set correct (THE single gating call)", peak RSS 791664 kB). This is the attempt that counts.
- **Set new226 (non-gating) failed.** It started at 14:31:41Z and died in the frozen `load_model` with
  `pyarrow.lib.ArrowMemoryError: malloc of size 4706112 failed`, before any output (ledger: exit 1, peak RSS
  739124 kB).
- **Fix (environment only):** pyarrow 26.0.1's default pool is mimalloc. The runner now also exports
  `ARROW_DEFAULT_MEMORY_POOL=system`, so pyarrow allocates through glibc malloc. This changes no value.
- **Re-run:** the runner skips the finished gating call and re-runs the unfinished sets.

## Follow-up: container restart during set tcov
- **What happened.** At about 17:52Z the container restarted, killing the runner during set `tcov` (non-gating).
  Sets `new226`, `all`, `all10` and `nomanufacturer` had already finished with exit 0.
- **The killed run.** It has no ledger RUN entry. Its partial files were moved, unread, to
  `results/P2Ranalysis/tcov.interrupted_20261204T1752Z/` (ledger NOTE "P2R section D runner interrupted…").
- **Re-run.** The runner was relaunched at 17:52:26Z with the same environment. `tcov`, `lofo`, `h4`, the four-family
  summary and the EXPLORATORY refit all exited 0.
- **Evidence for the P2 reproduction check** (above) is now in
  `results/P2Rexpl/EXPLORATORY_p2_repro_mallocfix/`, including `jdiff_vs_pinned_P2.txt` (ledger NOTE).
