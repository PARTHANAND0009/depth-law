P2R section D review against prereg/amendments/A_P2R_new_families.md and prereg/P2_prompt_vs_fact.md

Scope note: my system prompt named a different task (results/*_gate.md vs prereg/HR_revised.md). I followed your instructions and reviewed P2R only. Everything was read-only.

**Bottom line:** I found no issue that could change the confirmatory outcome. The gating result maps correctly to cell R1. All findings are procedural or about reporting.

## What I verified (all OK)
- **Frozen files are intact.**
  - Amendment sha256 is `9d97d157…c6a1`. `prereg/P2_prompt_vs_fact.md` matches `HASH_P2.txt` (`493b2c3c…`).
  - Every file listed in `prereg/amendments/A_P2R_new_families.sha256` re-hashes to its pin: `p2r_analysis.py`, `p2r_combine.py`, `g5_expl_object.R`, the weights pins, the runbook and `paper/{main,appendix,numbers,models}.tex`.
  - `git diff prereg-P2R HEAD` touches only two new non-frozen files: `analysis/p2r/p2r_budget_estimate.py` and `analysis/p2r_report/p2r_results_md.py`.
  - The `analysis/p2/` decision code (`p2_analysis.py/.R`, `p2_null*.R`, `p2_model.R`, `p2_mom.py`) is identical to tag `prereg-P2`.
  - The paper is untouched, which satisfies section 7.
- **Order of events.**
  - Rerun decision committed at a80e4f6 (11:59Z); attempt 1 of the gating call ran at 13:17Z.
  - S5 had finished at 13:17:11Z.
  - `check-cache --only-present` printed OK through the ledger immediately before each attempt (ledger lines 237 and 244).
  - The runbook D preflight holds: `p2_syncdest/_p2r_preflight/{hub_observed,weights_observed,weights_observed_at_start}.json` exist with `differences=[]`, the `arch_test_*` files show 3 passed, and attention is `eager` with softcap 50.
- **Gating call** (`results/ledger.jsonl` line 245):
  - Models are exactly Gemma-2-9B and Mistral-7B-v0.1. Seed 20261121, `--n-boot 1000 --n-perm 1000`, `boot=param`, `gating: true`.
  - Inclusion: 192 and 190 facts with ≥2 correct paraphrases (rule: ≥150), 20 of 20 relations each. nc=3.
  - Output hashes match the ledger: `p2_results.json` `526e0b03…`, `p2_decision.json` `33daa97f…`.
- **Sensitivity sets.** All have `gating:false`, the same `--runs`, nc=3 and `--primary correct`. h4 is tagged EXPLORATORY in the ledger.
- **Four-family summary** (`results/P2Ranalysis/four_family_summary.json`). Its inputs are the pinned P2 files (`5df75c9f…`, `b012b886…`) plus the counting P2R decision file. It does not report cross-call H3, as required.
- **Reproduction claim in the incident record.** I re-checked it from the scratch outputs:
  - The 8 P2 fit files are byte-identical.
  - The decision file has 4 differences and the results file 67, all floats with relative difference ≤1e-12 under `mom`/`raw`.
  - No flag differs.

## Findings, ranked by severity

### 1. Medium (procedural): the changed analysis environment has no formal deviation record
- **What changed.**
  - Attempt 2 of the gating call ran with `MALLOC_ARENA_MAX=2`.
  - The sensitivity sets also ran with `ARROW_DEFAULT_MEMORY_POOL=system`, which the gating call did not have.
  - Source: `scripts/run_p2r_sectionD.sh` lines 17 and 21.
- **Where it is recorded.**
  - `reports/p2r/INC-20261204-gating-memoryerror.md`, a non-frozen file. It was appended after the human's authorization: the ledger NOTE pins it at `c822a0d5…`, the current file is `4d17b70d…`, and the addition is 10 lines.
  - A ledger ADMIN NOTE (line 243).
  - Nothing in `prereg/deviations/`.
- **Is the repeat allowed by amendment section 4?** Yes, on the letter. Attempt 1 crashed at the memory cap without writing `p2_decision.json`. Attempt 2 used the same code: the ledger shows `p2r_analysis.py` `2f8e551d…` and `p2_analysis.py` `98653d9c…` for both attempts. Inputs (both manifests), seed and arguments were also identical. The env vars contradict no preregistered text, so strictly this is not a deviation.
- **Why record it anyway:**
  - the confirmatory call ran in a different environment from P2;
  - the P2 reproduction under the fix was not byte-identical;
  - gating and non-gating calls ran under different environments;
  - the authorization exists only in an editable report.
- **Recommendation:** the human installs a short write-once record in `prereg/deviations/` (human-only path). It should cite the incident file with its sha256 and both env settings.
- **Effect on the outcome: none.**
  - The primary rule depends only on the R null and the R fits, which were byte-identical in the P2 reproduction.
  - P2R MoM diffs are 0.082–0.231, so a 1e-15 perturbation cannot flip their sign.
  - The `ARROW_DEFAULT_MEMORY_POOL` change applies only to non-gating sets. Its "changes no value" claim was not tested, but an allocator should not change decoded values.

### 2. Medium (reporting): `reports/p2r/RESULTS.md` drops fit warnings that P2 section 4 requires to be reported
- **Gating fits:**
  - `results/P2Ranalysis/correct/fit_gemma-2-9b_correct_D4.json` has "Model failed to converge with max|grad| = 0.00219 (tol = 0.002)".
  - `fit_gemma-2-9b_correct_D2.json` is singular (frame = 0).
  - RESULTS.md line 60 shows only "singular fit D1 / D4 False / False". It has no warnings row, although P2's `reports/p2/RESULTS.md` line 64 had one.
- **Sensitivity sets:**
  - The table at RESULTS.md lines 124–137 drops P2's columns for singular fits/warnings, MoM diff and non-gating flags.
  - The lofo summary (line 146) gives only "2 singular of 40". Not reported: 7 convergence warnings in lofo (including a degenerate Hessian in Gemma drop0 D1), a degenerate Hessian in tcov Gemma D2, and singular fits in new226, all, all10 and nomanufacturer.
- **Effect on the outcome: none.** Under P2 section 4, warnings "do not change any rule". The D4 gradient barely exceeds tolerance. H1 and H1-alt fail on the REML D1 interval and the ICC threshold regardless.

### 3. Medium (decision needed): amendment 5(d) contradicts P2 on an H3 interval
- 5(d) says the Gemma–Mistral H3 correlation is "reported … with intervals in the L3 table, as in P2".
- P2 preregistered no interval for ρ, and `reports/p2/RESULTS.md` line 114 says "No interval for ρ was preregistered; none is reported."
- The decision file has no interval (`H3`: ρ 0.634, n=196), and RESULTS.md line 104 reports none.
- Computing one now would be a non-preregistered analysis. The human must decide: either "point estimate only, as in P2", or an interval labelled EXPLORATORY.
- Effect on the outcome: none.

### 4. Low–medium (reporting caveats): RESULTS.md omits caveats P2's report carried
- **No overclaim found:**
  - S and Lg are verbatim from the amendment.
  - Only cell R1 is asserted.
  - Non-gating sets are labelled "license nothing" (line 3, line 122).
  - h4 and the refit are labelled EXPLORATORY (lines 136–137, section 7).
  - The tally is restricted per 5(b) (line 120).
- **Missing compared with P2 (`reports/p2/RESULTS.md` lines 105, 107, 110–115, 122):**
  - **FAIL is not absence:** no line saying "FAIL / 'no' means the preregistered test did not show it, not evidence of absence".
  - **Caveats on the licensed sentence:** none of P2's (null mildly liberal in calibration; power 0.46 at a share of 0.10; conditional on covariates; includes answer identity).
  - **H3 caveats:** none.
  - **all10 small N:** no warning, although all10 has 57 Gemma and 31 Mistral facts, and Mistral's all10 ICC(1) is 0.075 [0.004, 0.163].
- **Selection signals worth surfacing in the appendix.** These are non-gating and license nothing.
  - all10 diverges sharply.
  - The Gemma D1 diff interval excludes 0 in `new226` [0.050, 0.347] and in `all` [0.036, 0.215].
  - The EXPLORATORY refit lowers the D1 fact share to 0.246 (Gemma) and 0.125 (Mistral).
- **Provenance gaps:**
  - The table omits the interrupted tcov attempt. It has only an ADMIN ledger note (line 251) and no RUN entry. The partial outputs are in `results/P2Ranalysis/tcov.interrupted_20261204T1752Z/`.
  - It also omits the 4 EXPLORATORY diagnostic/reproduction runs (ledger 239–242).
- Effect on the outcome: none.

### 5. Low: reproduction evidence lives in volatile scratch
- The P2 reproduction outputs and the `jdiff` comparison exist only under `/tmp/claude-0/-home-user-depth-law/79d106ca-74b7-5e19-8ef3-6880f992c1ff/scratchpad/p2repro/correct/`. The incident record keeps only their sha256 values.
- If this evidence is to support the acceptance in finding 1, it should be copied somewhere durable.
- Effect on the outcome: none.

### 6. Low: the ledger hashes only part of the code the gating call executed
- Ledger line 245 records `"dirty": true` at 52ff805.
- Its inputs hash only the two Python entry points, not the R scripts or `p2_mom.py` that compute every decision quantity.
- The current files equal tag `prereg-P2`, and the frozen-path guard makes an uncommitted edit unlikely, but the ledger cannot prove the state at run time.
- Effect on the outcome: none expected.

### 7. Low: labelling and foreseeability
- **h4 folder name.** The output directory `results/P2Ranalysis/h4` carries no EXPLORATORY in its name. This matches the P2 precedent, and the ledger and RESULTS.md label it.
- **Foreseeable crash.** The malloc-arena problem under the 1.8 GB cap was already met in the 2026-11-28 dry runs (`PROGRESS.md` line 9: the harness set `MALLOC_ARENA_MAX=1`). A pre-gating dry run of the analysis under the cap would have prevented attempt 1. This is a process lesson, not a violation.

## Q2: R1 mapping and per-rule PASS/FAIL (`results/P2Ranalysis/correct/p2_decision.json`) — correct
Both models have `status` ok and every input ok.

| rule (predicate) | Gemma-2-9B | Mistral-7B-v0.1 | outcome |
|---|---|---|---|
| fact share > 0 (`null_lt_0.01`) | True, p = 1/1001 | True, p = 1/1001 | PASS / PASS → **cell R1** |
| H1 | False (D1 diff CI [−0.026, 0.237]) | False ([−0.091, 0.175]) | FAIL / FAIL |
| H1-alt | False (ICC 0.408 < 0.5) | False (0.458 < 0.5) | FAIL / FAIL |
| no fixed layer (`icc1_upper_lt_0.15`) | False | False | FAIL / FAIL |
| it takes N paraphrases (H1 ∧ `nprime_ge_8`) | H1 False, n′ True | H1 False, n′ False | FAIL / FAIL |
| wording shifts together (H1 ∧ tf) | False | False | FAIL / FAIL |
| fact depth unexplained (`H1_alt`) | False | False | FAIL / FAIL |

- RESULTS.md section 4 and the four-family tally match.
- Gemma's n′ = 8 is borderline (G(8) = 0.806, CI [5, 15]). It is estimation only, and the rule is FAIL because H1 is False.

## Q3: statistics for the gating results
- Gating fits: none errored and no bootstrap refit failed (D1–D4, both models; the failure rule is >5%).
- D1 and D4 fits are non-singular. Gemma D4 carries the warning noted in finding 2.
- **Null:**
  - 1000 datasets, 0 failed refits, `null_model_singular` false.
  - Observed ICC(1) is 0.408 (Gemma) and 0.458 (Mistral); the null maxima are 0.078 and 0.041. So p sits at the 1/1001 floor by a wide margin, and the null's mild liberalness (0.020 in calibration) cannot matter.
  - The observed value in each null file equals the primary fit's ICC(1).
- CIs are parametric `bootMer` 95% percentile intervals, as preregistered.
- **MoM vs REML sign difference:** Gemma D4 has REML diff −0.044 but MoM diff +0.082. This is expected given the preregistered MoM offset and affects no rule.
- **Interpretive caution, already covered by Lg's "which includes answer-token identity":** the EXPLORATORY relation:object refit reduces the fact share substantially, most in Mistral (0.458 → 0.125 on D1).

## Q5: what the human must decide or do before the outcome enters the paper via G6
1. **Attempt 2 and the env fixes:** accept them, and decide whether to install the deviation/notes record in `prereg/deviations/` (finding 1).
2. **H3 interval:** resolve the 5(d) vs P2 conflict (finding 3).
3. **Independent reviews:** run them with fresh context and save them verbatim. `reports/gates/P2R/` does not exist yet. Also confirm which gate name the stop hook accepts.
4. **Apply the exhaustive R1 text of 5(c):**
   - S replaces the abstract's last sentence; the abstract must stay ≤200 words.
   - Lg goes at L2 (end of the bullet), L3, L4 (last sentence) and L5 (after the second sentence).
   - The L3 paragraph contains, in order: the per-model table with its fixed caption, Lg, no other rule sentences (none passed in both), the tally table with the fixed intro sentence, and the EXPLORATORY refit.
   - Fixed edits (i), (iii) and (iv).
   - Edit (ii): the "nine billion" Limitations sentence applies, because Gemma was run.
   - Add the Limitations sentence "The preregistered replication adds two families…".
   - FAIL rules are worded only as "the preregistered test did not show…".
5. **Numbers infrastructure:**
   - `scripts/make_numbers.py` has no P2R entries.
   - The frozen `config/required_macros.json` has no Gemma, Mistral or P2R entries; adding them needs a human-installed change (precedent: `prereg/deviations/INC-2026-11-25-required-macros.md`).
6. **Appendix:** the sensitivity tables must use P2's table format (5(d)), which currently differs (finding 2). Add the missing caveats (finding 4).
7. **Reporting obligation (section 7):** the R1 outcome must appear in every later paper version.
