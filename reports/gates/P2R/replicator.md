## P2R independent check

All seven items are CONFIRMED. I found no discrepancies.

**Scripts.** I did not write to `scratch/replicate/` because you asked for read-only, and a hook blocked shell writes that mention frozen paths. The scripts are in the scratchpad instead:
- `/tmp/claude-0/-home-user-depth-law/79d106ca-74b7-5e19-8ef3-6880f992c1ff/scratchpad/p2r_replicate/rep.py`
- `/tmp/claude-0/-home-user-depth-law/79d106ca-74b7-5e19-8ef3-6880f992c1ff/scratchpad/p2r_replicate/pfinal.py`
- `/tmp/claude-0/-home-user-depth-law/79d106ca-74b7-5e19-8ef3-6880f992c1ff/scratchpad/p2r_replicate/ledger.py`
- `/tmp/claude-0/-home-user-depth-law/79d106ca-74b7-5e19-8ef3-6880f992c1ff/scratchpad/p2r_replicate/ledger2.py`

They ran under `nice -n 10 prlimit --as=1800000000` with MALLOC_ARENA_MAX=2 and ARROW_DEFAULT_MEMORY_POOL=system. Total: 197 checks plus a separate p_final recount, 0 FAIL. I did not read `src/depthlaw/stats`, `src/depthlaw/detect` or any `results/*.md`. I did not re-run any R or bootstrap.

**File hashes (sha256 now on disk = ledger outputs):**
- `results/P2Ranalysis/correct/p2_results.json`: 526e0b03… (ledger line 245)
- `results/P2Ranalysis/correct/p2_decision.json`: 33daa97f… (ledger line 245)
- `results/P2Ranalysis/four_family_summary.json`: fc4024c5… (ledger line 255)
- `results/P2Rexpl/EXPLORATORY_p2r_object.json`: 73a47766… (ledger line 256)
- `reports/p2r/RESULTS.md`: da6845a3… (ledger line 258, the last generation)
- `results/P2analysis/correct/p2_results.json` / `p2_decision.json`: 5df75c9f…77557e4 / b012b886…6f8db4, the pins stated in amendment section 3.

### 1. RESULTS.md sections 2–5 against the JSON files — CONFIRMED
82 of 82 table cells and lines match the JSON after rounding to 3 decimals. That covers:
- **Section 2:** all cells.
- **Section 3:** every row for both models, 46 cells, including the 7 D1 variance shares, D2/D3, null p, singular flags, failed refits and p_final counts.
- **Section 4:** all of it — the 7 rule rows, the primary-target line, the "Other rules … none" line, the H3 line, and the S and Lg sentences, both word-for-word from the amendment's R1 row.
- **Section 5:** all 8 tally rows and the sha256 prefix.

Examples (claimed = mine):
- ICC(1) D1: Gemma 0.408 [0.337, 0.475], Mistral 0.458 [0.389, 0.524]
- diff D1: Gemma 0.104 [-0.026, 0.237], Mistral 0.038 [-0.091, 0.175]
- MoM diff D4: Gemma 0.082, Mistral 0.221
- n′: 8 [5.000, 15.000] and 4 [3.000, 5.000]
- G ceiling: 0.902 and 0.987
- H3: n_facts 196, rho 0.634, kbar [6.739, 5.889], disattenuated 0.766

I also recomputed H3 from the long CSVs. rho, kbar, G_kbar and the disattenuated value each match the decision file with absolute difference 0. The p_final curve counts recomputed from the raw `c*.parquet` curves (9000 curves per model, carriers < 3) are 63 / 495 for Gemma and 0 / 417 for Mistral, matching the JSON.

### 2. Rule outcomes per amendment section 5 — CONFIRMED
Each predicate was recomputed from `p2_results.json` against the preregistered thresholds and agrees with `p2_decision.json`.

| rule | Gemma | Mistral | holds |
|---|---|---|---|
| fact share > 0 (`null_lt_0.01`; p = 1/1001 in both) | PASS | PASS | yes |
| H1 | FAIL | FAIL | no |
| H1-alt | FAIL | FAIL | no |
| no fixed layer (`icc1_upper_lt_0.15`) | FAIL | FAIL | no |
| it takes N paraphrases (H1 and `nprime_ge_8`) | FAIL (H1 False; `nprime_ge_8` True) | FAIL | no |
| wording shifts together (H1 and `tf_gt_resid_D1`) | FAIL | FAIL | no |
| fact depth unexplained (`H1_alt`) | FAIL | FAIL | no |

The primary-target cell is **R1**. No other rule is PASS in both models.

### 3. Inclusion counts — CONFIRMED (independent of the frozen code)
Two independent sources: the run-dir behaviour chunks `b*.parquet` (3000 rows per model = 300 facts × 10 paraphrases, no duplicate rows) and the long CSVs.

| quantity | claimed | from b-chunks | from long CSV | diff |
|---|---|---|---|---|
| Gemma: facts with ≥ 2 correct paraphrases | 192 | 192 | 192 | 0 |
| Gemma: relations of those facts | 20 | 20 | 20 | 0 |
| Mistral: facts with ≥ 2 correct paraphrases | 190 | 190 | 190 | 0 |
| Mistral: relations of those facts | 20 | 20 | 20 | 0 |

- **Rows / facts in the fit:** Gemma 4185 / 207 and Mistral 3675 / 208 match the CSVs (difference 0). D2 rows 4092 / 3555 and D3 rows 4185 / 3675 also match.

### 4. ICC(1) D1 from `fits.D1.vc` — CONFIRMED
Formula from `analysis/p2/p2_model.R` (`p2_shares`): ICC1 = f / (f + rt + frame + ft + fc/nc + e/nc), with nc = 3.

| model | claimed `point.icc1` | mine | absolute difference |
|---|---|---|---|
| Gemma | 0.408236127297131 | 0.40823612729713005 | 9.4e-16 |
| Mistral | 0.458179514467709 | 0.45817951446770855 | 4.4e-16 |

D4, D2 and D3 ICC(1) and wording, diff, tf_minus_resid, nprime_G, share_total and G_ceiling also match, each within 1.2e-15.

### 5. Four-family `families_per_rule` — CONFIRMED
I rebuilt the family lists from the per-model predicates in the P2 and P2R decision files. All 8 lists match:
- fact_share_gt0: gemma2, llama31, mistral, olmo2 (4)
- H1: llama31 (1)
- single_prompt_poor: llama31 (1)
- H1_alt, no_fixed_layer, wording_shifts_together, fact_depth_unexplained: none (0 each)
- included: gemma2, llama31, mistral, olmo2 (4)

All 7 `per_model` entries in the summary are identical to their source decision files.

### 6. Ledger and git order — CONFIRMED
- **Attempts:** two ledger RUN entries ran `p2r_analysis.py --set correct`.
  - Line 238: 13:17:16Z, exit 1, output hashes null.
  - Line 245: 13:54:29–14:31:41Z, exit 0, `p2_decision.json` 33daa97f….
  - Only line 245 lists a hash for `p2_decision.json`, and git has a single commit of that file (b65010a).
- **Check-cache:** line 244 ran 13:54:28–13:54:29Z with exit 0, and is the entry directly before line 245. Its output `results/P2R/cachecheck_pregating.json` has `"differences": []`.
- **Same inputs and code:** both attempts have the same command and the same input hashes (`p2_analysis.py` 98653d9c…, `p2r_analysis.py` 2f8e551d…, both manifests). `git diff cffacfb 52ff805 -- analysis/` is empty.
- **Rerun decision committed first:**
  - `reports/p2r/RERUN_DECISION_20261204.md` has one commit, a80e4f6, committed 2026-12-04T11:59:23+00:00.
  - That is before attempt 1 (13:17:16Z) and attempt 2 (13:54:29Z).
  - The committed blob's sha256 (1ffb5d30…) equals the current file and ledger NOTE line 236.

### 7. EXPLORATORY labelling — CONFIRMED
- **Filename:** `results/P2Rexpl/EXPLORATORY_p2r_object.json`.
- **Ledger tag:** line 256, "EXPLORATORY P2R answer-identity refit (…)", with status field "EXPLORATORY".
- **File status field:** the file's top-level `"status": "EXPLORATORY"`.

### Definitions that could give a different value
- **"Facts with ≥ 2 correct paraphrases" (192/190) is not the number of facts in the fit (207/208).** The `correct` set keeps every correct cell, so 15 Gemma and 18 Mistral facts with exactly one correct paraphrase are in the fit. Correctness is per paraphrase, out of 10, independent of carrier.
- **ICC(1) and the "fact" variance share are different quantities.** ICC(1) leaves relation variance out of the denominator; the "fact" share in the section 3 variance table includes it (Gemma 0.333 vs ICC(1) 0.408). RESULTS.md labels this.
- **n′ CIs are integers printed with 3 decimals** ("5.000, 15.000").
- **The ledger does not record environment variables.** That attempt 2 used MALLOC_ARENA_MAX=2 is documented only in the incident record. "Identical code" here rests on matching input hashes, not identical git_head: the two attempts ran at cffacfb and 52ff805, both with dirty=true.
- **"Immediately before":** an ADMIN NOTE (line 243, 13:54:28Z) comes just before the check-cache entry. No RUN entry sits between check-cache (line 244) and the gating call (line 245).

### Verdict
| # | check | verdict |
|---|---|---|
| 1 | RESULTS.md sections 2–5 vs JSON (82 cells; all of sections 4 and 5) | CONFIRMED |
| 2 | Rule outcomes, cell R1, no other rule PASS in both | CONFIRMED |
| 3 | Inclusion counts 192/20, 190/20 (run dirs and long CSVs) | CONFIRMED |
| 4 | ICC(1) D1 from vc = `point.icc1` (both models) | CONFIRMED |
| 5 | Four-family `families_per_rule` vs P2 and P2R decision files | CONFIRMED |
| 6 | One writing attempt; check-cache exit 0 right before it; rerun decision committed first | CONFIRMED |
| 7 | EXPLORATORY label in filename, ledger tag, status field | CONFIRMED |
