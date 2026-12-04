# EXPLORATORY: object-controlled fact share, P2R (Gemma-2-9B, Mistral-7B-v0.1)

This analysis is not preregistered and licenses nothing. It does not change the preregistered outcome, which stays
cell R1. The human gave GO on 2026-12-04 after skeptic findings 1–2.

**Fixed before any fit:** the method, decision rule and paper wording are in `results/P2Rexpl/INTERPRETATION.md`,
committed in f83abf4 with the code `analysis/p2r_report/EXPLORATORY_objnull.{py,R}`.

**Sources:**
- `results/P2Rexpl/EXPLORATORY_objnull/EXPLORATORY_objnull_gemma-2-9b_n1000_1000.json`;
- `results/P2Rexpl/EXPLORATORY_objnull/EXPLORATORY_objnull_Mistral-7B-v0.1_n1000_1000.json`.

**Ledger runs:** "EXPLORATORY P2R object-controlled fact share: Gemma-2-9B FULL …" and "… Mistral-7B-v0.1 FULL …".
Both exited 0. The Gemma pilot was a code check only and is not reported.

**Design:** set `correct`, outcome D1. The model is the frozen P2 formula plus `(1|relation:object)` and
`(1|object first token)`. Interval: parametric bootMer, 1000 resamples, 95% percentile. Null: parametric, 1000
datasets. Seed 20261121.

| | Gemma-2-9B | Mistral-7B-v0.1 |
|---|---|---|
| rows / facts / relation:object levels / first-token levels | 4185 / 207 / 118 / 93 | 3675 / 208 / 116 / 92 |
| status; singular; convergence warnings | ok; False; none | ok; False; none |
| object-controlled fact share [95% CI] | 0.248 [0.148, 0.343] | 0.125 [0.069, 0.188] |
| object share (relation:object + first token) [CI] | 0.156 [0.042, 0.280] | 0.382 [0.270, 0.487] |
| of which relation:object / first token (point) | 0.007 / 0.148 | 0.125 / 0.258 |
| wording share (point) | 0.516 | 0.451 |
| null p (floor 1/1001); failed null refits | 0.000999; 0 of 1000 | 0.000999; 0 of 1000 |
| null distribution: 99th percentile / maximum | 0.058 / 0.069 | 0.031 / 0.040 |
| failed bootstrap refits (fact share) | 0 | 0 |
| wall time on 3 cores; peak RSS | 1465 s; 588756 kB | 792 s; 403812 kB |
| decision rule (CI lower > 0 and null p < 0.01) | **shows it** | **shows it** |

**Outcome under INTERPRETATION.md: both models show it.**

For comparison, the preregistered fact share (ICC(1), D1, no object terms) was 0.408 [0.337, 0.475] in Gemma and
0.458 [0.389, 0.524] in Mistral (`reports/p2r/RESULTS.md` section 3). Adding the object terms lowers the point
estimates to the values above.

**Pre-committed L3 sentence, filled from the files.** This is a draft for G6 and is not in the paper. Its use needs a
human decision, recorded as a deviation, because amendment 5(c) says "Nothing else":
> "In an exploratory analysis that was not preregistered, adding random intercepts for the answer within each relation
> and for the answer's first token, the fact share on correctly answered prompts remained above zero in both
> \GemmaTwoNineB{} (0.248 [0.148, 0.343], null $p$ ≤ 0.001) and \MistralSevenB{} (0.125 [0.069, 0.188], null $p$ ≤ 0.001)."

In the paper the numbers would enter through `make_numbers.py`. INTERPRETATION.md adds no other text for this
outcome.

**Limits:**
- It is post hoc: it was run after the skeptic saw the preregistered results.
- The null and interval are model-based (parametric) and condition on the covariates. The frequency covariate is a
  PROXY.
- Answer identity is modelled by two random intercepts. Any other answer-token property they miss still counts as
  "fact".
