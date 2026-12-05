# G6 responses (reviews at commit 7307b43; fixes after it)

## Verdict table
| review | file | verdict | outcome-changing issue | status after fixes |
|---|---|---|---|---|
| claim-auditor | `claim-auditor.md` | REVISE | none (no number wrong; all fixed sentences match 5(c)) | text fixes done; layout record needs human install |
| citation-verifier | `citation-verifier.md` | REVISE | none (37/37 entries exist; 2 citations PARTIAL) | both citations reworded; `verify_bib.py` still needs a run with working TLS certificates (human) |
| replicator | `replicator.md` | FAIL (4 of 294 macros) | none | the 4 MoM values reproduce exactly with the frozen code (below) |

Paper after fixes: `check_numbers` ok (ledger "check_numbers on G6 paper (final after review fixes)"); compiles with no
undefined references (Tectonic, macOS); the body ends on page 8 (Conclusion), Limitations starts page 9
(`reports/g6/main_G6_applied.pdf`).

## claim-auditor
| # | finding | response |
|---|---|---|
| 0 | could not run check_numbers (hook) | run by Claude through the ledger after every edit; last: exit 0 |
| 1 | appendix cites the uninstalled layout record | human installs `reports/pending_frozen_changes/P2R/APPLY_P2R_layout.sh` (record updated below) |
| 2 | P2 `tab:sens` move has no record | added to the layout record as change 3, with the human's decision ("your wish") quoted; appendix layout item names it |
| 3 | comparator lost in the answer-identity sentence | restored: "in \MistralSevenB{} it exceeds the remaining fact share (point estimates)"; recorded in the layout record |
| 4 | "method and wording fixed before it ran" overstates | now "method, decision rule and its first sentence fixed before it ran; the sentence on answer-identity shares was added after the results", and the agreement interval "added after the results" |
| 5 | "complete record" omits the Modal record and session notes | appendix item "D-P2R (compute platform)" added. The 5(c) section 0 tokenizer-check disclosure: not found by Claude under that reference; not added (open for the human) |
| 6 | environment item imprecise | now "under the first setting …; the second, used only for non-gating sets, was not tested this way" |
| 7 | D2/D3 not reported | appendix item "Not in the paper: the secondary outcomes D2 and D3 and the per-model counts of undefined D1/D4 curves, preregistered for reporting, are in the released results files." (pre-existing since G5 for P2) |
| 8 | undefined-curve counts not in the paper | same item as 7 |
| 9 | title "Two Preregistered Studies" | not changed: the replication is a registered amendment of Study 2, not a third study. Human may decide otherwise |
| 10 | abstract has no exploratory clause | human choice A; no change |

## citation-verifier
| # | finding | response |
|---|---|---|
| 1 | mallen2023popqa (popularity, not pretraining frequency); hernandez2024linearity (no frequency analysis) | line 91 now: "Pretraining frequency \citep{kandpal2023longtail,razeghi2022frequencies} and popularity \citep{mallen2023popqa} predict accuracy; co-occurrence relates to linear relation representations \citep{merullo2025linear} \citep[introduced by][]{hernandez2024linearity}." |
| 2 | geva2023dissecting is information-flow, not tracing | intro: "causal tracing and interventions on information flow locate the layers that matter" |
| 3 | verify_bib.py fails on macOS TLS certificates | Claude's run with the certifi bundle was blocked by the guard hook (environment override is human-only). Human: run Python's "Install Certificates.command" (or run the script in Linux) and rerun `scripts/verify_bib.py` through `scripts/log_run.py`. Manual check by the reviewer: 37/37 match |
| 3 (resolved) | verify_bib rerun | after the human installed Python's CA certificates, the human reran it through the ledger ("G6 verify_bib (after certificate install)"): "verify_bib: ok (37 entries)", exit 0 |
| minor | olmo2025two year 2024; nakagawa 2013 vs 2012 online | not changed (key names only; bib years are the cited versions) |

## replicator
| # | finding | response |
|---|---|---|
| MoM | prMomDiff{DOne,DFour}{Gemma,Mistral} not reproduced by the reviewer's Henderson-III variants | Claude reran the frozen estimator (`analysis/p2/p2_analysis.py` mom() → `analysis/p2/p2_mom.py` henderson3, frozen with P2) on the gating long CSVs: `analysis/p2r_report/G6_mom_repro.py` → `results/P2Rexpl/G6_mom_repro.json` (ledger "G6 check: P2R MoM diff recomputed with the frozen P2 code"). Recomputed vs stored: Gemma D1 0.2313185366531629 vs 0.2313185366531615; Gemma D4 0.0820730805805918 vs 0.0820730805805883; Mistral D1 0.2273872770914406 vs 0.2273872770914413; Mistral D4 0.2212224406495279 vs 0.2212224406495287. The paper values are the frozen code's output; the reviewer did not read the code by design. The code docstring fixes the estimator (sequential relation, frame, relation:frame, fact; diff on raw components) |
| MoM (root cause, 2026-12-05) | human asked whether the replicator or the code is wrong | `mom_rootcause.md`: inputs identical; the replicator's sequential Type-I values differ because numpy `pinv`'s default cutoff keeps numerically-zero singular values (projection traces 156.001/343.001 for Gemma); with the standard cutoff its own code gives the paper values to 15 digits. Its "Henderson III" values use different, non-sequential quadratic forms, not the preregistered sequential order fixed in `p2_mom.py`. The code is right |
| H3 | rho 0.63403 vs 0.6337 (ties) | same value at 3 dp; no change |
| warnings | two EXPLORATORY refit variants carry lme4 convergence warnings | those macros (explPrLpFactDOneGemma, explPrObjBaseDFourGemma) are not cited in the paper text; no change |
| objnull hashes | output directory logged with hash None | the JSON hashes match the numbers.tex input header and their single commits; noted |

## Not done at this gate (by instruction or human-only)
- Required-macros install (`reports/pending_frozen_changes/P2R_G6/APPLY_P2R_required_macros.sh`): stopped before it, as instructed.
- Layout deviation install (human).
- `scripts/integrity_summary.py` rerun (deviation count, review table): after the installs; on macOS its guard tests need pytest and Linux `chattr`/`lsattr`, so it may need a Linux run.
