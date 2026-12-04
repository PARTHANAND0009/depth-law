# P2R: responses to the reviews (replicator, stats-reviewer, claim-auditor, skeptic; saved verbatim in this folder)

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
| 3 | Amendment 5(d) ("H3 with intervals") conflicts with P2, which preregistered no interval for ρ. | Human decision 2026-12-04: 5(d) fixes no method, so no preregistered interval. Point estimate in the main text; EXPLORATORY bootstrap interval in the appendix: [0.527, 0.725], N = 196 facts, B 2000 (`results/P2Rexpl/EXPLORATORY_h3_rho_boot.json`, ledger EXPLORATORY). RESULTS.md section 4 updated. | done |
| 4 | Missing caveats (FAIL is not absence; P2's caveats on the licensed sentence; all10 small N) and provenance gaps (interrupted tcov, diagnostic runs). | Added: the FAIL-is-not-absence line; a pointer to P2's caveats, which apply to the same frozen test (no new numbers typed); an all10 small-N caution read from the file; provenance rows for the interruption, the 4 EXPLORATORY diagnostics and the attempt-2 authorization. | done |
| 5 | The reproduction evidence was in volatile scratch. | Copied unchanged to `results/P2Rexpl/EXPLORATORY_p2_repro_mallocfix/`, with `jdiff_vs_pinned_P2.txt` (ledger NOTE with file hashes). | done |
| 6 | The ledger hashes only the Python entry points, not the R scripts or `p2_mom.py`. | The reviewer verified that these equal tag `prereg-P2`. For future runs: add `--in` for the R and MoM files. Not changed retroactively. | noted |
| 7 | The h4 folder name lacks EXPLORATORY; the crash was foreseeable (2026-11-28 dry runs used `MALLOC_ARENA_MAX=1`). | h4 follows the P2 precedent and is labelled in the ledger and RESULTS.md. Process lesson accepted: a dry run of the analysis under the cap should precede a gating call. | noted |
| Q5.4–5.7 | Paper text (amendment 5(c), R1), `make_numbers.py` entries, frozen `config/required_macros.json`, appendix tables, reporting obligation. | Not started. The paper stays as tagged until G6 (amendment section 7). New required macros need a human-installed change (precedent INC-2026-11-25). | for G6 |

## Claim-auditor: REVISE (no number wrong; no sentence states the contrast is absent)
| item | finding | response | status |
|---|---|---|---|
| A, RESULTS 97–102, GATE 16–21 | Bare "FAIL" / "no" in the rule tables reads as absence; worst for "fact depth unexplained". | Cells now read "shown (PASS)" / "not shown (FAIL)"; the column is "shown in both models?" with "no: not shown by the preregistered test in both". The caveat sits directly under the table. | done |
| A, RESULTS 64 | (rt + frame) − (ft + e/nc) CI excludes 0 below; may be read against "wording shifts together". | Row labelled as the input to that predicate (which also needs H1). A new descriptive table in section 4 lists, per rule, the estimates it reads and where each CI lies against the threshold. | done |
| A, GATE 27 | Label "wording − fact" should be "wording − ICC(1)". | Fixed. | done |
| A, GATE 31–32 | "in Llama only"; "All other rules: 0 of 4" lacks a verb. | Now "met in Llama (1 of 4)", "met in 0 of 4", with the not-independent caveat. | done |
| B, RESULTS 111–114 | H3 "open decision" is stale. | Section 4 now states the human decision and reports the EXPLORATORY interval with its ledger RUN and file hash. | done |
| B, RESULTS 146–147 | h4 MoM cells "MISSING" without a reason. | Now "not computed (the frozen code fits no MoM for h4)" (`analysis/p2/p2_analysis.py` lines 373–376). | done |
| B, RESULTS 166–186 | EXPLORATORY refit table omits the Gemma D1 `logprob` convergence warning. | Warnings column added (two warnings: Gemma D1 logprob, Gemma D4 base). Pipes in warning text are now escaped, which also fixes a broken table row in section 3. | done |
| B, INC 30, 50, 70 | "changes no computed value", "does not change arithmetic", "changes no value" (ARROW) are unsupported. | The incident file is not edited: the pending installer pins its sha256. Corrections are in `reports/p2r/INC-20261204-gating-memoryerror.ERRATA.md`. The deviation record to be installed already states both points correctly. | done |
| D | Paper has no P2R content. | Agreed; paper unchanged until G6. | — |

## Skeptic: weak accept as a procedural result
| # | finding | response | status |
|---|---|---|---|
| 1 | "Fact share > 0" was a near-certain test: observed ICC(1) 5–11× the null maximum; no minimum effect bound was preregistered. | Agreed as a description. The test, threshold and cell sentences are frozen (P2 section 6; amendment 5(c)). This can't be changed after the data. Lg already says only "above zero". For G6: the paper reports the ICC(1) with CI next to the sentence, as 5(d) requires. No new test. | for G6 |
| 2 | Answer identity carries much of the fact share (EXPLORATORY refit: D1 0.408 → 0.246, 0.458 → 0.125). The refit is partial (relation:object only; singleton objects; no CI, no null). S lacks the caveat that Lg has. | (i) S is fixed verbatim by 5(c). Keeping it or adding the caveat as a recorded deviation is a **human decision** (GATE_P2R.md item 3). (ii) The object-controlled null with CIs is a new EXPLORATORY analysis. It needs new R code and a **GO** (GATE_P2R.md item 4). Not started. | **Human decision** |
| 3 | The fact share may track how well a fact is known; `all10` is lower but confounded; frequency control is a PROXY. | Agreed. The all10 caution is already in RESULTS.md section 6, and it licenses nothing. `n_correct_templates` as a covariate would be a new EXPLORATORY analysis; not run. The PROXY label for `log_cooc_proxy` will be in the G6 L3 table note. | noted |
| 4 | H1 read as absent in the tally; boilerplate "not evidence of absence" is wrong in the other direction for three rules whose CIs exclude the condition. | The tables now say "not shown". A descriptive per-rule table states where each CI lies against its threshold: "no fixed layer" CIs entirely above 0.15; tf − resid CIs entirely below 0; Gemma ICC(1) D1 CI entirely below 0.5; all H1 diff CIs include 0. No new test. | done |
| 5 | Procedural: env vars not in ledger, deviation not installed, dirty=true, R scripts unhashed, incident record edited after its first pin, ARROW untested. | Null files byte-identical in the P2 reproduction: rechecked with `cmp`, added to the errata. The 5 interrupted `tcov` fits are byte-identical to the re-run: rechecked with `cmp`. The deviation install is with the human. The other items match stats-reviewer findings 1, 6 and 7, already noted. The incident record's git history holds every version; the installer pins the current one. | noted |
| 6 | Selection: none found; `occupation` has 1 fact per model in `correct`. | Noted; set `all` covers it. | noted |
| 7 | RESULTS `all` Gemma "9000 / 300" vs 8937 rows in the D1 fit; refit warnings omitted. | The column now reads the D1 fit's `n_rows` ("rows in D1 fit / facts in set": 8937 / 300). Warnings are added (claim-auditor B). | done |
| 8 | "4 of 4 families" must not reach the paper; two were known before. | GATE_P2R.md now says not independent, and internal only. The paper uses the 5(b) tally only. | done |
