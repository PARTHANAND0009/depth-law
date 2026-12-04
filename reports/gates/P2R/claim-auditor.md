P2R sentence-level claim audit (read-only; no files written, no scripts run beyond git object checks)

OVERALL: Every number I checked is in the cited results files. Cell R1 is correctly assigned and the S and Lg sentences are verbatim from the amendment. No sentence says the paraphrase-minus-fact contrast (H1) is zero or refuted, or that the two shares are equal. Three things need fixing:
- the bare "FAIL" / "no" wording of the rule tables, which breaks amendment 5(c) wording;
- one unsupported "changes no value" claim in the incident report;
- one omitted warning in the EXPLORATORY table.

Paper: no P2R content (details at the end).

Checked against: `results/P2Ranalysis/correct/p2_decision.json`, `results/P2Ranalysis/correct/p2_results.json` (Gemma), `results/P2Ranalysis/four_family_summary.json`, `results/P2Rexpl/EXPLORATORY_p2r_object.json`, `results/P2Ranalysis/{new226,all10}/p2_decision.json`, `results/logs/p2_gpu_run_20261204T074417Z.log`, git objects.

Not independently checked by me, because the replicator already covered RESULTS sections 2-5 (82 cells, 197 checks, 0 FAIL):
- the `all`, `nomanufacturer`, `tcov`, `lofo` and `h4` rows;
- the "curves with p_final" counts;
- the Modal provenance hashes and the ledger timestamps.

Where the table below says OK for a number, I read it from a file myself.

### A. The H1 contrast (REQUIRED CHECK)

The contrast numbers are exactly as in the decision file. Gemma 0.104 [-0.026, 0.237] and Mistral 0.038 [-0.091, 0.175] match `diff_D1` and `diff_D1_ci`. D4 also matches: -0.044 [-0.171, 0.096] and 0.090 [-0.052, 0.228].

| file:line | sentence | verdict | reason |
|---|---|---|---|
| RESULTS.md:55 | "diff = wording − ICC(1) D1 [CI] \| 0.104 [-0.026, 0.237] \| 0.038 [-0.091, 0.175]" | OK | Exact numbers. Stated as an estimate with CI and no claim about zero. |
| RESULTS.md:60 | D4 diff row | OK | Exact numbers. |
| RESULTS.md:97 | "H1 \| FAIL \| FAIL \| no" | FIX | The bare FAIL and "no" in the "holds in the replication" column read as absence. Amendment 5(c) requires "the preregistered test did not show …". The caveat is only at line 108, after the next heading. Relabel the cells "not shown" and the column "shown in both?". |
| RESULTS.md:98-101 | H1-alt, no fixed layer, it takes N paraphrases, wording shifts together: FAIL / FAIL / no | FIX | Same as line 97. |
| RESULTS.md:102 | "fact depth unexplained \| FAIL \| FAIL \| no" | FIX | This is the worst case. FAIL on a rule named "unexplained" reads as "fact depth is explained". Use "not shown by the preregistered test". |
| RESULTS.md:108 | "FAIL / 'no' means the preregistered test did not show the condition; it is not evidence of its absence" | OK | Correct wording. It should sit directly under the table. |
| RESULTS.md:64 | "(rt + frame) − (ft + e/nc) … -0.318 [-0.392, -0.248]" and "-0.223 [-0.299, -0.145]" | OK (number) | Gemma matches `tf_minus_resid` and its CI. It is the input to the "wording shifts together" predicate. The CI excludes zero on the negative side, so a reader may take it as evidence against wording-shifts-together. Add "(input to the wording-shifts-together predicate)". |
| RESULTS.md:126-127 | "wording_shifts_together … none \| 0", "fact_depth_unexplained … none \| 0" | OK | This is a tally of families meeting a condition, which the amendment allows. |
| RESULTS.md:127 | "H1_alt \| none \| 0" | OK | Same. |
| RESULTS.md:136-147 | non-gating rows (new226, all, all10, nomanufacturer, tcov, h4, lofo) | OK | The numbers I checked (new226, all10) match. They are labelled non-gating and "license nothing". Several diff D1 CIs exclude zero here (new226 Gemma 0.196 [0.050, 0.347]; all Gemma 0.122 [0.036, 0.215]; all10 both models). No sentence draws a conclusion from them. |
| RESULTS.md:149 | all10 caution (N small, selected on consistency) | OK | Numbers match: 57 and 31 facts. |
| GATE_P2R.md:16-21 | verdict table: H1 / H1-alt / no fixed layer / it takes N / wording shifts / fact depth unexplained: FAIL, "no" | FIX | Same bare-FAIL problem as RESULTS 97-102. The caveat at line 30 is below the table. |
| GATE_P2R.md:27 | "diff (wording − fact) [CI] \| 0.104 [−0.026, 0.237] \| 0.038 [−0.091, 0.175]" | FIX (minor) | The numbers are right (0.512−0.408 and 0.496−0.458). The label should be "wording − ICC(1)", not "− fact". Fact share in the total-variance table is a different quantity (0.333 / 0.395). |
| GATE_P2R.md:30 | "FAIL means the preregistered test did not show the condition; it is not evidence of absence." | OK | Correct. |
| GATE_P2R.md:31-32 | "H1, and 'it takes N paraphrases', in Llama only (1 of 4). All other rules: 0 of 4." | FIX (minor) | The numbers match `families_per_rule`. "All other rules: 0 of 4" omits the verb. Write "met in 0 of 4 families (not independent)". "in Llama only" can be read as absent elsewhere. Write "met in Llama (1 of 4)". |
| responses.md:12-20 | all rows | OK | None states an absence. |
| RERUN_DECISION and INC files | all | OK | They contain no H1-contrast claim. |
| amendment 5(c) R1 row, lines 71-72 | S and Lg | OK | R1 asserts only a fact share above zero. The lines say nothing about H1, the contrast or equality of shares. Line 78 adds an H1 sentence only if H1 is PASS in both models, which it is not (FAIL, FAIL). |

### B. Other sentences

| file:line | sentence | verdict | reason |
|---|---|---|---|
| RESULTS.md:104-106 | Primary target PASS/PASS, cell R1, S and Lg verbatim | OK | `null_lt_0.01` is true in both models; `null_p_D1` = 0.000999 = 1/1001. S and Lg match amendment lines 71 verbatim. They carry "on correctly answered prompts", and Lg carries "which includes answer-token identity". Scope is Gemma-2-9B and Mistral-7B-v0.1 only. |
| RESULTS.md:107 | "Other rules PASS in both models …: none" | OK | Every H1-family flag is false in both models. |
| RESULTS.md:109 | P2 caveats apply unchanged; answer-identity in the fact share, see section 7 EXPLORATORY | OK | Correctly pointed. |
| RESULTS.md:111-114 | H3: n_facts 196, rho 0.634, kbar [6.739, 5.889], disattenuated 0.766; "No interval … conflict is an open human decision" | OK | Numbers match the decision file. The reading of amendment 5(d) is accurate: 5(d) wants intervals, P2 preregistered none. Update needed: `results/P2Rexpl/EXPLORATORY_h3_rho_boot.json` now exists (commit 7726392, "human decision on amendment 5(d)"), so "open" and "no interval" are stale. Neither RESULTS nor GATE mentions the file; it is correctly labelled EXPLORATORY inside. |
| RESULTS.md:116-128 | Four-family tally, "NOT independent", 4 / 1 / 0 / 0 / 1 / 0 / 0 | OK | Matches `families_per_rule`. All seven rows appear, and the 5(b) caveat is present. |
| RESULTS.md:130 | "reported only as this tally, never in the abstract, a contribution bullet, a heading or the conclusion" | OK | Matches 5(b). |
| RESULTS.md:39-44, 49-69 | inclusion counts (192/20 and 190/20), rows/facts, ICC(1), wording shares, n′ [5, 15] and [3, 5], G ceilings, singular and warning flags | OK | I spot-checked Gemma D1/D4, the (rt+frame) row, the n′ CI and the D1 variance shares against the files. They match. The replicator covered the rest. |
| RESULTS.md:65 | "null p ≤ 0.001 (floor 1/1001)" | OK | |
| RESULTS.md:146-147 | h4 rows "MISSING / MISSING" for MoM | FIX (minor) | CLAUDE.md rule 2 wants "MISSING: <reason>". Line 189 says "MISSING: none", which contradicts these two cells. |
| RESULTS.md:166-186 | EXPLORATORY answer-identity table | FIX | The heading is labelled EXPLORATORY and the numbers match the JSON (Gemma D1 object 0.246 / 0.166; Mistral D1 0.125 / 0.378). But the Gemma D1 `logprob` fit has a convergence warning in the JSON ("max\|grad\| = 0.00374878") that the table omits, and the table has no warnings column. Add the warning, since stats-reviewer finding 2 asked for warnings to be reported. |
| GATE_P2R.md:12-21 | verdict table | OK | Numbers match, apart from the wording fixes in A. |
| GATE_P2R.md:33-34 | "D1 fact share 0.408 → 0.246 (Gemma) and 0.458 → 0.125 (Mistral)" | OK | Labelled EXPLORATORY and "licenses nothing". Matches the JSON. |
| GATE_P2R.md:40-41 | "7 of 7 CONFIRMED; 197 checks, 0 FAIL" and "no outcome-changing issue; R1 mapping correct; 7 findings" | OK | Matches `replicator.md` and `stats-reviewer.md`. |
| GATE_P2R.md:44-52 | incident summary | OK | Consistent with INC and RESULTS. |
| GATE_P2R.md:9 | "`P2R` is not a gate in `gates.yaml`" | OK | `gates.yaml` has only PREREG-R. |
| GATE_P2R.md:63 | PROGRESS wording | OK | Not checked in detail; the 856d366 to 2c27563 commit sequence is consistent. |
| responses.md:5-9, 13-20 | responses to reviews | OK | Consistent with RESULTS. Row 3 correctly leaves H3 as a human decision, but see the stale note above. |
| RERUN_DECISION:3-30 | "pilot projection C3 52.3 min against 73 min remaining", "finished after 41 min of 75; deviations pending: 1", ok=True complete carriers 3 of 3 | OK | Matches the driver log (lines 16, 48, 83, 86). Commits 29089f8, dd0f575, 4f3e753, f3adfde and 0057677 all exist. |
| RERUN_DECISION:22-26 | the Llama deviation is a no-op under amendment section 3 | OK | Matches amendment line 29. |
| INC:6-10, 14-16, 33-51, 56-82 | attempt 1 timeline, peak RSS 436268 kB, reproduction check, attempt 2, new226 failure, restart | OK | The timestamps and RSS values agree with RESULTS lines 16-33. I cannot independently verify VmSize figures such as 1256868 kB. |
| INC:29-31 | "It changes no code, input, seed, cap, or any computed value." | UNSUPPORTED | Lines 38-44 of the same file show the reproduction was NOT byte-identical: 67 + 4 float differences, up to 2.51e-15 relative, in the MoM fields. Line 49-51 says the cause "cannot be confirmed". Fix: "changes no code, input, seed or cap; computed values differed at floating-point rounding level (≤2.51e-15 relative, MoM fields only), with no decision flag changed." |
| INC:69-70 | "ARROW_DEFAULT_MEMORY_POOL=system … This changes no value." | UNSUPPORTED | No reproduction check was run for this change. It applies to non-gating sets only, so no confirmatory claim is affected. Fix: "not tested; applied to non-gating sets only". |
| INC:49-51 | "Capping malloc arenas does not change arithmetic" | FIX | Asserted as fact but contradicted by the observed 1e-15 differences. Write "is not expected to". |

### C. Preregistered tests and structure

- **Missing preregistered tests:** none. RESULTS reports every headline rule for both models (Section 4), the four-family tally (Section 5), H3 as a point estimate (Section 4) and D2/D3 as secondary outcomes (Section 3). The sensitivity sets are non-gating. H4 is labelled EXPLORATORY. The structure and fixed-edit rules of amendment 5(c) concern the paper and are untouched.
- **Open item:** the H3 interval conflict, a human decision (see the stale note above).
- **Everything non-gating:** `new226`, `all`, `all10`, `nomanufacturer`, `tcov`, `lofo`, `h4` are marked "license nothing" or EXPLORATORY.

### D. Paper check (amendment section 7)

I searched `paper/*.tex`, `paper/numbers.tex` and `paper/appendix.tex` for P2R, Gemma-2, Mistral, "preregistered replication", "nine billion" and "further model families". The only hits are the `\GemmaTwoNineB` and `\MistralSevenB` macro definitions in `paper/models.tex:12-13`, which the amendment says exist at the tag. No P2R result, S, Lg, tally or optional Limitations sentence is in the paper. The paper stays as tagged prereg-P2R until G6.

### Summary
- **UNSUPPORTED:** 2 (INC:29-31 and INC:69-70, both "changes no value").
- **FIX:** 11 items:
  - the bare FAIL / "no" / "fact depth unexplained" wording (RESULTS 97-102 and GATE 16-21, counting each table once) and GATE 27 and 31-32;
  - RESULTS 64 (add the predicate note);
  - RESULTS 146-147 (MISSING without reason);
  - RESULTS 166-186 (missing logprob warning);
  - INC 49-51;
  - the stale "open decision" for H3 at RESULTS 114 and responses.md row 3.
- No number is wrong. No sentence claims the contrast is absent or the shares equal.

All paths are absolute under /home/user/depth-law, for example /home/user/depth-law/reports/p2r/RESULTS.md and /home/user/depth-law/reports/p2r/INC-20261204-gating-memoryerror.md.

VERDICT: REVISE (no BLOCK condition: the R1 sentences are evidenced, no preregistered test is unreported, and the paper is untouched)