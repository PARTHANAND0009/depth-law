# Errata to INC-20261204 (claim-auditor, 2026-12-04)

The incident record `reports/p2r/INC-20261204-gating-memoryerror.md` is not edited. Its sha256
9984096011fdf2900ab7dc04f71f58ff36b4be78f8094425ca200ad34a97184b is pinned by the pending deviation installer
`reports/pending_frozen_changes/P2R/APPLY_P2R_analysis_env.sh`. These corrections apply to it. Source:
`reports/gates/P2R/claim-auditor.md`, section B.

| line | as written | corrected |
|---|---|---|
| 30 | "It changes no code, input, seed, cap, or any computed value." | It changes no code, input, seed or cap. In the P2 reproduction, computed values differed at floating-point rounding level: at most 2.51e-15 relative, in the MoM fields only. No decision flag changed. The R fit files and both null files were byte-identical (null files: `reports/gates/P2R/skeptic.md` finding 5; rechecked with `cmp` against `results/P2analysis/correct/`). |
| 50 | "Capping malloc arenas does not change arithmetic." | Capping malloc arenas is not expected to change arithmetic. The observed rounding-level differences are not explained, and the cause cannot be confirmed (same line). |
| 70 | "`ARROW_DEFAULT_MEMORY_POOL=system` … This changes no value." | Not tested. The setting applies to the non-gating sets, the summary and the refit only, not to the gating call. |

The deviation record to be installed (`D-P2R-20261204-analysis-env.md`) already states both points correctly ("differ in
67 / 4 float values … maximum relative difference 2.51e-15"; "was not tested separately"). It needs no change.
