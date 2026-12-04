## Hostile review: P2R preregistered replication (Gemma-2-9B, Mistral-7B-v0.1)

**Bottom line.** The R1 verdict is computed correctly, and every number I checked matches its file. The replication sentence is true as worded in Lg, but it carries almost no information. The test it rests on could hardly have failed. The one quantity that would make it informative (fact share net of answer identity) gets only exploratory point estimates, and it drops sharply. I found no forking path that could change the outcome.

### Ranked findings

**1. HIGH (affects the licensed sentence: what it is worth). "Fact share > 0" was a near-certain test.**
- **Effect against the null:**

  | model | observed ICC(1) D1 | null 99th percentile | null maximum (1000 datasets) | observed / null maximum |
  |---|---|---|---|---|
  | Gemma | 0.408 | 0.062 | 0.078 | ~5x |
  | Mistral | 0.458 | 0.033 | 0.041 | ~11x |

  Source: `results/P2Ranalysis/correct/null_{gemma-2-9b,Mistral-7B-v0.1}_correct_D1.json`. p sits at the 1/1001 floor, so the test cannot express magnitude.
- **The outcome was predictable before any data.** Already known when the amendment was written (amendment section 0):
  - P2: 0.310 (Llama) and 0.422 (OLMo).
  - G1: 0.37–0.64.
  - Amendment 5(b) itself concedes the four-family version is "licensed … whatever P2R shows".
- **What the null rules out.** H0 is fact variance exactly 0, given four covariates, the carrier effect and the wording terms. Facts in these relations differ in their answer token, so no one believes H0. The only realistic way to fail was a MISSING model, not the test.
- **What was not done.** No minimum effect size or equivalence bound was preregistered. Rejecting a nil null twice is not replicating a substantive property.
- **Most likely alternative:** answer-token readout dynamics (finding 2).

**2. HIGH (affects what "fact share" means; the S sentence carries no caveat). Answer identity does a large part of the work, and the refit controls for it only partly.**
- **Refit drops** (`results/P2Rexpl/EXPLORATORY_p2r_object.json`), D1 and D4 fact share:

  | model | D1 | D4 |
  |---|---|---|
  | Gemma | 0.408 → 0.246 | 0.478 → 0.241 |
  | Mistral | 0.458 → 0.125 | 0.445 → 0.102 |

  - In Mistral D1, the object share (0.378) is three times the remaining fact share.
- **How much the objects repeat.** I counted this from the `correct` long CSVs and `materials/facts_v1.jsonl`:
  - 126 of 207 facts (Gemma) and 132 of 208 (Mistral) share their (relation, object) with another fact in the fit.
  - Several relations are near-categorical (facts / objects): continent 12/3, instrument 13/3, music_genre 7/2, sport_position 9/2 and 10/3, native_language 15/5, employer 8/3.
- **The measurement favours this explanation.** D1 is the layer from which p(object first token) stays at least half its final value, read at the carrier's final position. That is a readout of a token, so properties of the token itself are the obvious confound.
- **Why the refit is incomplete:**
  1. `(1|ro)` is relation:object. Objects that appear in more than one relation (20 in Gemma, 19 in Mistral, e.g. languages) stay inside "fact".
  2. 81 and 76 ro levels are singletons. For those facts, the split between fact and object is set only by REML's assumption of one common ro variance.
  3. The refit has no CI and no null. Whether "fact share > 0" survives once answer identity is removed is untested.
- **Wording.** Lg includes "which includes answer-token identity". The abstract sentence S (amendment 5(c)) does not; the caveat appears only in an earlier abstract sentence about Llama and OLMo.

**3. MEDIUM (interpretation). The fact share may track how well a fact is known, or frequency that the covariate misses.**
- **all10 is much lower** (`results/P2Ranalysis/all10/p2_results.json`): Gemma 0.248 [0.144, 0.347] and Mistral 0.075 [0.004, 0.163], against 0.408 and 0.458 in `correct`. P2 showed the same pattern (Llama 0.231, OLMo 0.310).
- **But all10 is confounded.** It keeps 9 relations in Gemma and 6 in Mistral, mostly geography and language, with 37 and 23 ro levels. That restricts the range and changes the relation mix, so it is ambiguous evidence.
- **What has been ruled out:**
  - Final confidence of each prompt (the `logprob` refit: 0.407 and 0.459, essentially unchanged).
  - Selection on correct cells (set `all`: 0.392 and 0.449).
- **What has not been tested:** a fact-level measure of how well the fact is known. `n_correct_templates` is already in the long CSVs and is not used.
- **Frequency control is a PROXY.** `log_cooc_proxy` is a DCLM count, and neither model's pretraining corpus is known. Any frequency variance it misses lands in "fact".
- **Ruled out by runs already made:** relation mix (`nomanufacturer`), template variance (`tcov`, `lofo`: ICC D1 0.357–0.434 and 0.423–0.534).

**4. MEDIUM (presentation that changes how readers take H1 and the other rules).**
- **H1 is described as if it were absent.**
  - `reports/gates/P2R/GATE_P2R.md` lines 31–32: "H1 … in Llama only (1 of 4)".
  - The paper's tally gives "k of four" = 1 for H1. A reader will take that as H1 absent in three families.
  - The data are inconclusive, not negative:
    - D1 diff point estimates are positive in both new models: 0.104 [−0.026, 0.237] and 0.038 [−0.091, 0.175].
    - All four MoM diffs are positive (0.231/0.227 D1; 0.082/0.221 D4).
    - Only Gemma's D4 diff is negative (−0.044).
- **The abstract shows only the near-certain rule.** Under 5(c), the abstract keeps P2's H1 clause ("in one model") and adds only S. It never says H1 was tested in two more models and not shown. This is preregistered, but a reviewer will call it selective emphasis.
- **The boilerplate is wrong in the other direction for three rules.** "FAIL is not evidence of absence" does not fit where the intervals exclude the condition:
  - "No fixed layer" needs ICC upper < 0.15. The lower bounds are 0.337 and 0.389, so the data contradict it.
  - "Wording shifts together": tf − resid is −0.318 [−0.392, −0.248] and −0.223 [−0.299, −0.145]. Both exclude 0 in the opposite direction, as in P2 (−0.323, −0.168).
  - H1-alt in Gemma D1: the upper bound 0.475 is below 0.5.
- These are informative negative estimates that the reports bury. The consistent replicated pattern is descriptive: fact × paraphrase variance exceeds systematic wording variance in all four models.

**5. LOW (not a forking path for R1). The repeated gating call and the environment changes.**
- **Identical runs.** Ledger lines 238 and 245 and the two `.time` files show the same command and input hashes. Attempt 1 wrote nothing.
- **P2 reproduction under `MALLOC_ARENA_MAX=2`.** I checked the files in `results/P2Rexpl/EXPLORATORY_p2_repro_mallocfix/` against the pinned P2 files:
  - All 8 fit files are byte-identical, and so are both null files. The incident record mentions only the fits; the null files are the ones that gate R1.
- **Determinism across the container restart.** The 5 fits in `results/P2Ranalysis/tcov.interrupted_20261204T1752Z/` are byte-identical to the re-run `tcov` fits.
- **Margin.** With the null margin of finding 1, no environmental effect could flip R1.
- **Procedural gaps remain:**
  - The ledger does not record environment variables.
  - The deviation record is not installed (pending the human).
  - Both attempts ran with `dirty=true`.
  - The ledger does not hash the R scripts.
  - The incident record was edited after its pin.
  - `ARROW_DEFAULT_MEMORY_POOL=system` applied to the non-gating sets only.

**6. LOW. Selection.**
- Models were chosen by published knowledge-QA accuracy (the scope is stated). The switch from Mistral v0.3 to v0.1 happened before any outputs, with tokenizers only.
- Carriers and nc = 3 were fixed in advance, and the gating set was fixed by the preregistration. I found no selection.
- Note: in the `correct` set, `occupation` has 1 fact in each model, so relations are very unevenly represented. Set `all` addresses this.

**7. LOW. Number accuracy.**
- Every number I checked in RESULTS.md sections 3, 6 (including lofo) and 7, and in GATE_P2R.md, matches the files, with one exception:
  - RESULTS.md section 6, `all`, Gemma: reports "9000 / 300", but the D1/D4 fits used 8937 rows, because the 63 curves with p_final = 0 were dropped (`results/P2Ranalysis/all/p2_results.json`, `fits.D1.n_rows`). The generator reads `n_rows` at model level.
- Section 7 has no warnings column, so it omits the Gemma D1 `logprob` refit's convergence warning (max|grad| 0.00375).

**8. Presentation only. Use of 5(b).** RESULTS.md section 5 complies. GATE_P2R.md's "fact share > 0 in 4 of 4 families" is acceptable in an internal report but must not reach the paper. Two of the four were known before the replication, so it is not four confirmations.

### Which findings affect the licensed sentence
- **Affect it:** 1 and 2 (how much it is worth and what it means; the S sentence has no caveat), and 3 (interpretation).
- **Presentation, but material to reader inference:** 4.
- **Procedural or presentation only:** 5–8.

### What I would demand before believing a substantive replication sentence
1. Run the frozen parametric null and bootMer CIs on the model with `(1|relation:object)` plus a cross-relation `(1|object_first_token)` term, in both new models. Report the fact share with its interval.
2. A preregistered minimum-effect bound, not a nil null.
3. A fact-level covariate for how well the fact is known (`n_correct_templates`).
4. Ideally, the subject-position patching follow-up already listed in `reports/p2/RESULTS.md` section 8.

### Verdict
**Weak accept** for the replication component as a procedural result. The sentence is correctly licensed, numerically sound and free of forking paths, but it is nearly uninformative. It drops to **reject as it stands** if S goes into the abstract without the answer-identity caveat while the object-controlled fact share remains untested.

**The one experiment most likely to change my mind:** the frozen fact-share null with bootMer CIs, refitted with relation:object and object-first-token random effects in Gemma-2-9B and Mistral-7B-v0.1.
- If the fact share stays clearly above the null with a lower CI bound well above 0 (Mistral's point estimate is 0.125), I would move to accept.
- If it fails, "fact share above zero" amounts to "answer tokens differ".

### Files
- /home/user/depth-law/reports/p2r/RESULTS.md
- /home/user/depth-law/reports/gates/P2R/GATE_P2R.md
- /home/user/depth-law/prereg/amendments/A_P2R_new_families.md
- /home/user/depth-law/results/P2Ranalysis/correct/null_gemma-2-9b_correct_D1.json
- /home/user/depth-law/results/P2Ranalysis/correct/null_Mistral-7B-v0.1_correct_D1.json
- /home/user/depth-law/results/P2Ranalysis/correct/p2_decision.json
- /home/user/depth-law/results/P2Rexpl/EXPLORATORY_p2r_object.json
- /home/user/depth-law/analysis/g5/g5_expl_object.R
- /home/user/depth-law/results/P2Ranalysis/all/p2_results.json
- /home/user/depth-law/results/P2Ranalysis/all10/p2_results.json
- /home/user/depth-law/results/P2Rexpl/EXPLORATORY_p2_repro_mallocfix/
- /home/user/depth-law/results/P2Ranalysis/tcov.interrupted_20261204T1752Z/
- /home/user/depth-law/results/P2Ranalysis/four_family_summary.json