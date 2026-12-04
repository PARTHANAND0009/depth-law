# P2R: responses to the reviews (replicator, stats-reviewer; saved verbatim in this folder)

## Replicator: 7 of 7 CONFIRMED, no discrepancy
| note from the replicator's "definitions" section | response |
|---|---|
| The ledger does not record environment variables. | Recorded in `reports/p2r/INC-20261204-gating-memoryerror.md` and in the pending deviation record `reports/pending_frozen_changes/P2R/D-P2R-20261204-analysis-env.md` (human install, see below). |
| Facts with ≥ 2 correct paraphrases (192/190) differ from facts in the fit (207/208). | That is the frozen inclusion rule versus the `correct` cells. RESULTS.md section 2 and section 3 label them separately. No change. |
| ICC(1) differs from the "fact" share of total variance. | Already labelled in RESULTS.md section 3. No change. |

## Stats-reviewer: no issue changes the confirmatory outcome; R1 mapping correct
| # | finding | response | status |
|---|---|---|---|
| 1 | The environment change has no formal deviation record. | Drafted a write-once deviation `reports/pending_frozen_changes/P2R/D-P2R-20261204-analysis-env.md` and the human-only installer `APPLY_P2R_analysis_env.sh` (frozen folder; human path). | **Human: run the installer, or say no.** |
| 2 | RESULTS.md drops fit warnings and singular fits. | Generator updated. RESULTS.md now has: singular D1–D4 and warnings with messages for the gating fits (Gemma D4: max\|grad\| 0.00219 > tol 0.002; Gemma D2 singular); per-set gating flag, MoM diffs, singular and warning columns; per-set lists of singular fits and warnings; lofo warning list (8). Regenerated through the ledger. | done |
| 3 | Amendment 5(d) ("H3 with intervals") conflicts with P2, which preregistered no interval for ρ. | No interval was computed. RESULTS.md reports the point estimate only and names the conflict. Proposal: "point estimate only, as in P2", because an interval would be a new, non-preregistered analysis. | **Human decision.** |
| 4 | Missing caveats (FAIL is not absence; P2's caveats on the licensed sentence; all10 small N) and provenance gaps (interrupted tcov, diagnostic runs). | Added: the FAIL-is-not-absence line; a pointer to P2's caveats, which apply to the same frozen test (no new numbers typed); an all10 small-N caution read from the file; provenance rows for the interruption, the 4 EXPLORATORY diagnostics and the attempt-2 authorization. | done |
| 5 | The reproduction evidence was in volatile scratch. | Copied unchanged to `results/P2Rexpl/EXPLORATORY_p2_repro_mallocfix/`, with `jdiff_vs_pinned_P2.txt` (ledger NOTE with file hashes). | done |
| 6 | The ledger hashes only the Python entry points, not the R scripts or `p2_mom.py`. | The reviewer verified that these equal tag `prereg-P2`. For future runs: add `--in` for the R and MoM files. Not changed retroactively. | noted |
| 7 | The h4 folder name lacks EXPLORATORY; the crash was foreseeable (2026-11-28 dry runs used `MALLOC_ARENA_MAX=1`). | h4 follows the P2 precedent and is labelled in the ledger and RESULTS.md. Process lesson accepted: a dry run of the analysis under the cap should precede a gating call. | noted |
| Q5.4–5.7 | Paper text (amendment 5(c), R1), `make_numbers.py` entries, frozen `config/required_macros.json`, appendix tables, reporting obligation. | Not started. The paper stays as tagged until G6 (amendment section 7). New required macros need a human-installed change (precedent INC-2026-11-25). | for G6 |
