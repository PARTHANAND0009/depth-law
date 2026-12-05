## G6 replication check: P2R and EXPLORATORY numbers (commit 7307b43)

I checked all 294 `\pr*` and `\explPr*` macros in `paper/numbers.tex`. 290 match the result files. The 4 MoM-diff macros do not match my independent recomputation. I could not pin down which Henderson-III estimator the project used. All 4 have the same sign as mine, and no rule outcome depends on them.

Scope and constraints:
- No R was used and no model was refit. I did not read `src/depthlaw/stats`, `src/depthlaw/detect`, any `results/*.md` report, or the project's analysis code. The one exception is `results/P2Rexpl/INTERPRETATION.md`, which holds the decision rule.
- Scripts are in `/private/tmp/claude-501/s/315615974947/scratchpad/replicator/`: `recompute.py`, `compare.py`, `sha_check.py`, `h3probe.py`, `h3probe2.py`, `momprobe.py`, `momprobe2.py`. My values are in `mine.json` in the same folder.
- The repo was not modified. The project hook `protect_frozen.py` blocks any shell command that contains both a write pattern and a frozen path name, even when the only write goes to the scratchpad. So the scripts take repo paths, including `paper/numbers.tex` and `results/ledger.jsonl`, as command-line arguments and only read them.

### What I recomputed and from what
- **Lowest level, raw P2R chunks** (`results/P2/P2-{gemma-2-9b-0057677-20261204T074433Z, Mistral-7B-v0.1-0057677-20261204T080950Z}/chunks/{b,c}*.parquet`):
  - I rebuilt D1 and D4 from the per-layer `p_object` curves, using L=42 for Gemma and L=32 for Mistral. They match every row of the `long_*_correct.csv` files: 4185 and 3675 rows, none unmatched, max difference 1e-16.
  - From the same chunks I rebuilt correct cells, inclusion counts, rows, facts and cells. I also rebuilt the sensitivity fact counts: `new226` via `materials/facts_v1_not_in_G1.json`, plus `all`, `all10` and `nomanufacturer`.
  - The p_final = 0 curve counts (63 and 0) and the < 1e-4 counts (495 and 417) match `p2_results.json`.
- **From each fit's variance components** (`fit_*.json`):
  - ICC(1), wording share, diff, template+frame minus residual, G(k), n′, the G ceiling and the bands, for D1–D4.
  - All sensitivity sets and all 20 leave-one-frame-out fits.
  - The section 6 object refit: fact share and object share.
  - The object-controlled fit: fact share, relation:object share, first-token share, and their sum.
- **Null p**: p = (1 + #{null ≥ observed}) / (1 + successful refits). The individual null draws are not stored. The stored null maximum (0.078, 0.041, 0.069, 0.040) is below the observed value in every case, so the count is 0 and p = 1/1001 for both the gating null and the object-controlled null.
- **Rules**: I applied the predicates of P2 sections 5–6 and amendment 5(a)/(c) myself. The P2R per-model values are mine. For Llama and OLMo I read the fields of the pinned `results/P2analysis/correct/p2_decision.json`. My four-family lists equal `families_per_rule` in `four_family_summary.json`.
- **H3**: Spearman correlation of per-fact mean D1 from the long CSVs; k̄ = cells/facts; G(k̄) and the disattenuated value from the D1 components. For the EXPLORATORY interval I ran my own bootstrap over facts (B=2000, 5 seeds).
- **Object-controlled test**: n_ro and n_oft come from the `aug_*_n1000_1000.csv` files. Each aug CSV equals the gating long CSV plus two columns, and its objects match `materials/facts_v1.jsonl`. I applied the INTERPRETATION.md rule myself.
- **Read only, not recomputed**: every bootstrap interval end, because the resample draws are not stored. The same goes for the n′ interval, the null maximum and 99% quantile, n_sim, n_failed, and B (1000 and 2000).

### Ledger and sha256
- **MATCH** (current sha256 equals the last ledger output record):
  - `correct/p2_results.json` (526e0b03…, ledger line 245) and `p2_decision.json` (33daa97f…, line 245)
  - `four_family_summary.json` (fc4024c5…, line 255)
  - `EXPLORATORY_h3_rho_boot.json` (57856213…, line 261) and `EXPLORATORY_p2r_object.json` (73a47766…, line 256)
  - `INTERPRETATION.md` (59878cdf…, line 264)
  - `p2_results.json` for `new226`, `all`, `all10`, `nomanufacturer`, `tcov` and `lofo` (lines 247–253)
  - `paper/numbers.tex` (fa8246eb…, line 272) and `paper/generated/prsens.tex` (389d2681…, line 273)
  - The pinned P2 files 5df75c9f… and b012b886… (line 107)
- **Input records only**: the run `manifest.json` files and the two `long_*_correct.csv` files match every ledger record that cites them as inputs.
- **No ledger hash**: `EXPLORATORY_objnull_{gemma-2-9b,Mistral-7B-v0.1}_n1000_1000.json` and both `aug_*.csv`. The ledger runs record their output as a directory with the hash `None`. The JSONs' current hashes (713a6648…, 982da890…) do match the input-hash header of `numbers.tex`. Each file has a single git commit (af5d9f5, 769d71e), and the JSON point values match the run logs `objnull_{gemma,mistral}.out`.
- `INTERPRETATION.md` was committed at 19:07:44 in f83abf4, before the first objnull run started at 19:07:53. It has not changed since.

### Table
"Paper value" is the macro value, because the paper renders these numbers through the macros. 156 of the 294 macros are referenced in `main.tex`, `appendix.tex` or `generated/*.tex`, and all referenced macros are defined. "Mine" is shown at the macro's precision.

**Gating set: inclusion and counts**

| macro | paper | mine | status |
|---|---|---|---|
| prNcUsed | 3 | 3 | CONFIRMED |
| prNBoot | 1,000 | – | READ-ONLY |
| prStatus Gemma / Mistral | included / included | included / included | CONFIRMED |
| prIncFacts Gemma / Mistral | 192 / 190 | 192 / 190 | CONFIRMED |
| prIncRel Gemma / Mistral | 20 / 20 | 20 / 20 | CONFIRMED |
| prNRows Gemma / Mistral | 4,185 / 3,675 | 4185 / 3675 | CONFIRMED |
| prNFacts Gemma / Mistral | 207 / 208 | 207 / 208 | CONFIRMED |
| prNCells Gemma / Mistral | 1,395 / 1,225 | 1395 / 1225 | CONFIRMED |

**Gating set: Gemma point estimates**

| macro | paper | mine | status |
|---|---|---|---|
| prIccDOne | 0.408 | 0.408 | CONFIRMED |
| prDiffDOne | 0.104 | 0.104 | CONFIRMED |
| prWordingDOne | 0.512 | 0.512 | CONFIRMED |
| prIccDTwo / prDiffDTwo | 0.435 / 0.067 | 0.435 / 0.067 | CONFIRMED |
| prIccDThree / prDiffDThree | 0.364 / 0.218 | 0.364 / 0.218 | CONFIRMED |
| prIccDFour / prDiffDFour / prWordingDFour | 0.478 / -0.044 / 0.434 | same | CONFIRMED |
| prBandDOne / prBandDFour | moderately fact-stable (both) | same | CONFIRMED |
| prNprime | 8 | 8 | CONFIRMED |
| prGCeil | 0.902 | 0.902 | CONFIRMED |
| prTfResid | -0.318 | -0.318 | CONFIRMED |
| prNullP | 0.0010 | 0.0010 | CONFIRMED (from stored null maximum) |
| **prMomDiffDOne** | **0.231** | **0.198** (Henderson III) / 0.229 (sequential Type I) | **MISMATCH** |
| **prMomDiffDFour** | **0.082** | **0.046** / 0.085 | **MISMATCH** |

**Gating set: Mistral point estimates**

| macro | paper | mine | status |
|---|---|---|---|
| prIccDOne | 0.458 | 0.458 | CONFIRMED |
| prDiffDOne | 0.038 | 0.038 | CONFIRMED |
| prWordingDOne | 0.496 | 0.496 | CONFIRMED |
| prIccDTwo / prDiffDTwo | 0.398 / 0.174 | same | CONFIRMED |
| prIccDThree / prDiffDThree | 0.382 / 0.187 | same | CONFIRMED |
| prIccDFour / prDiffDFour / prWordingDFour | 0.445 / 0.090 / 0.534 | same | CONFIRMED |
| prBandDOne / prBandDFour | moderately fact-stable (both) | same | CONFIRMED |
| prNprime | 4 | 4 | CONFIRMED |
| prGCeil | 0.987 | 0.987 | CONFIRMED |
| prTfResid | -0.223 | -0.223 | CONFIRMED |
| prNullP | 0.0010 | 0.0010 | CONFIRMED (from stored null maximum) |
| **prMomDiffDOne** | **0.227** | **0.185** (Henderson III) / 0.227 (Type I) | **MISMATCH** |
| **prMomDiffDFour** | **0.221** | **0.197** / 0.221 | **MISMATCH** |

**Gating set: read-only values**

All of these equal the file values exactly.

| macros | Gemma | Mistral |
|---|---|---|
| IccDOne Lo, Hi | 0.337, 0.475 | 0.389, 0.524 |
| DiffDOne Lo, Hi | -0.026, 0.237 | -0.091, 0.175 |
| WordingDOne Lo, Hi | 0.451, 0.575 | 0.433, 0.563 |
| IccDTwo Lo, Hi | 0.368, 0.500 | 0.326, 0.470 |
| DiffDTwo Lo, Hi | -0.059, 0.196 | 0.031, 0.315 |
| IccDThree Lo, Hi | 0.298, 0.429 | 0.311, 0.447 |
| DiffDThree Lo, Hi | 0.091, 0.346 | 0.060, 0.325 |
| IccDFour Lo, Hi | 0.400, 0.545 | 0.376, 0.515 |
| DiffDFour Lo, Hi | -0.171, 0.096 | -0.052, 0.228 |
| WordingDFour Lo, Hi | 0.374, 0.499 | 0.465, 0.603 |
| Nprime Lo, Hi | 5, 15 | 3, 5 |
| TfResid Lo, Hi | -0.392, -0.248 | -0.299, -0.145 |
| NullNSim, NullFailed | 1000, 0 | 1000, 0 |
| NullMax, NullNinetyNine | 0.078, 0.062 | 0.041, 0.033 |

**Rule outcomes and replication cell**

| macro | paper | mine | status |
|---|---|---|---|
| prHOne, prHOneAlt (both models) | not met | not met | CONFIRMED |
| prRuleFactShare (both models) | shown | shown | CONFIRMED |
| prRuleHOne, HOneAlt, NoFixedLayer, SinglePromptPoor, WordingTogether, FactUnexplained (both models) | not shown | not shown | CONFIRMED |
| prReplFactShare | yes | yes | CONFIRMED |
| prRepl for the other 6 rules | no | no | CONFIRMED |
| prCell | R1 | R1 | CONFIRMED |
| prNullRatioMin | 5.2 | 5.25 | CONFIRMED |

**Four-family tally**

| macro | paper | mine | status |
|---|---|---|---|
| prTallyFactShare K / Fams | 4 / Gemma-2-9B, Llama, Mistral-7B, OLMo | same | CONFIRMED |
| prTallyHOne K / Fams | 1 / Llama | same | CONFIRMED |
| prTallySinglePromptPoor K / Fams | 1 / Llama | same | CONFIRMED |
| prTally HOneAlt, NoFixedLayer, WordingTogether, FactUnexplained | 0 / none | same | CONFIRMED |
| prTallyIncluded | 4 | 4 | CONFIRMED |

**H3 agreement**

| macro | paper | mine | status |
|---|---|---|---|
| prHThreeN | 196 | 196 | CONFIRMED |
| prHThreeRho | 0.634 | 0.6337 (file: 0.63403; difference 0.00028) | CONFIRMED at 3 dp |
| prHThreeKbar Gemma / Mistral | 6.74 / 5.89 | 6.739 / 5.889 | CONFIRMED |
| prHThreeG Gemma / Mistral | 0.790 / 0.867 | 0.7903 / 0.8670 | CONFIRMED |
| prHThreeDisatt | 0.766 | 0.7656 (file: 0.7659) | CONFIRMED at 3 dp |
| explPrHThreeLo | 0.527 | 0.527 (seed 20261121); 0.516–0.527 over 5 seeds | CONFIRMED within Monte Carlo spread |
| explPrHThreeHi | 0.725 | 0.725; 0.723–0.729 over 5 seeds | CONFIRMED within Monte Carlo spread |
| explPrHThreeB | 2,000 | – | READ-ONLY |

**EXPLORATORY section 6 refit (`EXPLORATORY_p2r_object.json`)**

| macro | Gemma (paper = mine) | Mistral (paper = mine) | status |
|---|---|---|---|
| ObjFact D1 / D4 | 0.246 / 0.241 | 0.125 / 0.102 | CONFIRMED |
| ObjObj D1 / D4 | 0.166 / 0.244 | 0.378 / 0.376 | CONFIRMED |
| ObjLpFact D1 / D4 | 0.241 / 0.242 | 0.127 / 0.117 | CONFIRMED |
| LpFact D1 / D4 | 0.407 / 0.478 | 0.459 / 0.445 | CONFIRMED |
| ObjBase D1 / D4 | 0.408 / 0.478 | 0.458 / 0.445 | CONFIRMED |
| NObjects | 118 | 116 | CONFIRMED |

**EXPLORATORY object-controlled test**

| macro | Gemma (paper = mine) | Mistral (paper = mine) | status |
|---|---|---|---|
| OcFact | 0.248 | 0.125 | CONFIRMED |
| OcObj | 0.156 | 0.382 | CONFIRMED |
| OcRo | 0.007 | 0.125 | CONFIRMED |
| OcOft | 0.148 | 0.258 | CONFIRMED |
| OcNullP | 0.0010 | 0.0010 | CONFIRMED |
| OcNRo / OcNOft | 118 / 93 | 116 / 92 | CONFIRMED |
| OcShows | yes | yes | CONFIRMED |
| OcObjLarger | no | yes | CONFIRMED |
| OcFact Lo, Hi | 0.148, 0.343 | 0.069, 0.188 | READ-ONLY |
| OcObj Lo, Hi | 0.042, 0.280 | 0.270, 0.487 | READ-ONLY |
| OcNullMax | 0.069 | 0.040 | READ-ONLY |

**Sensitivity table (`prsens.tex`), plus the D4 sensitivity macros**

All point values are CONFIRMED; the `Lo` columns are READ-ONLY. Values are paper = mine.

| set | Gemma: facts, ICC D1, diff D1, lo | Gemma: ICC D4, diff D4, lo | Mistral: facts, ICC D1, diff D1, lo | Mistral: ICC D4, diff D4, lo |
|---|---|---|---|---|
| New (`new226`) | 153, 0.364, 0.196, 0.050 | 0.409, 0.099, -0.050 | 155, 0.444, 0.065, -0.092 | 0.428, 0.123, -0.045 |
| All cells | 300, 0.392, 0.122, 0.036 | 0.479, -0.027, -0.116 | 300, 0.449, 0.024, -0.069 | 0.475, 0.016, -0.080 |
| All10 | 57, 0.248, 0.425, 0.234 | 0.343, 0.272, 0.069 | 31, 0.075, 0.799, 0.628 | 0.111, 0.756, 0.566 |
| NoManu | 195, 0.401, 0.120, -0.006 | 0.464, -0.018, -0.146 | 196, 0.462, 0.030, -0.094 | 0.437, 0.105, -0.032 |
| Tcov | 207, 0.411, 0.098, -0.029 | 0.484, -0.058, -0.182 | 208, 0.457, 0.040, -0.089 | 0.444, 0.091, -0.049 |

**Leave-one-frame-out ranges (min–max)**

All CONFIRMED.

| quantity | Gemma | Mistral |
|---|---|---|
| ICC D1 | 0.357–0.434 | 0.423–0.534 |
| diff D1 | 0.056–0.196 | -0.115–0.116 |
| ICC D4 | 0.433–0.499 | 0.417–0.494 |
| diff D4 | -0.081–0.029 | -0.007–0.144 |

### Definition ambiguities that changed my values
1. **MoM diff.** The P2 prereg says "Henderson-III" and defines the inputs: residualise on the 4 covariates plus carrier, then take carrier-averaged cell means. It does not say which quadratic forms are used.
   - My Henderson-III forms give 0.198, 0.046, 0.185 and 0.197 (Gemma D1, Gemma D4, Mistral D1, Mistral D4).
   - Sequential Type-I sums of squares in the order relation, frame, relation×frame, fact give 0.229, 0.085, 0.227 and 0.221. That reproduces Mistral at 3 dp but not Gemma.
   - The raw components from Type I are within about 1% of the file's `mom.raw` values, but not exactly equal. For example, Gemma D1 residual: 0.0014019 mine vs 0.0014086 in the file.
   - Every variant gives MoM diff > 0, matching the file's sign. The MoM values feed only H1 and H1-alt, which already fail on REML: the diff intervals include 0, and ICC(1) is below 0.5. So no rule outcome changes.
2. **H3 rho and tied means.** Per-fact mean D1 values are sums of discrete (l+1)/L values, so many facts tie. Floating-point summation order decides whether those ties survive.
   - Means rounded to 12 dp (exact ties): 0.633748.
   - Unrounded variants with different summation order: 0.63356–0.63396.
   - File value: 0.634026, which I could not reproduce exactly.
   - All of these round to 0.634, and the disattenuated value rounds to 0.766 in every case except my unrounded row-mean variant, which gives 0.765.
3. **Inclusion count.** Counting facts with ≥ 2 correct paraphrases among all correct cells, or only among cells with a defined D1, gives the same result (192 and 190).
4. **Fit warnings.** Two exploratory refit variants carry lme4 convergence warnings in the file: Gemma D1 "logprob" (max|grad| 0.0037) and Gemma D4 "base" (0.0022). They feed explPrLpFactDOneGemma and explPrObjBaseDFourGemma.

VERDICT: FAIL. 290 of 294 macros were confirmed or read correctly. The 4 MoM-diff macros (prMomDiffDOne/DFour for Gemma and Mistral) could not be reproduced. The prereg does not specify the estimator, and all 4 have the same sign as mine, so no rule or cell outcome changes.
