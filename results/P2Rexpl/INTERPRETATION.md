# INTERPRETATION (written and committed before any fit): EXPLORATORY object-controlled fact-share test, P2R

**Status:** EXPLORATORY. It is not preregistered, it licenses no preregistered sentence, and it cannot change the
preregistered P2R outcome (amendment 5(c) cell R1).
- **Origin:** human GO on 2026-12-04, after `reports/gates/P2R/skeptic.md` findings 1–2 ("the one experiment most likely
  to change my mind").
- **Condition (a):** this file is committed before any fit.
- **Condition (b):** time one model first (Gemma-2-9B) and report the CPU estimate. Run Mistral-7B-v0.1 only if both
  models finish by 2026-12-20; otherwise stop and ask the human.

## Method (fixed here; code committed with this file)
**Code:**
- `analysis/p2r_report/EXPLORATORY_objnull.py` (driver: adds the object and its first token);
- `analysis/p2r_report/EXPLORATORY_objnull.R` (fit, CI and null).

**Data:** the gating input, unchanged: `results/P2Ranalysis/correct/long_{gemma-2-9b,Mistral-7B-v0.1}_correct.csv`.
Rows: set `correct`, outcome D1, non-missing D1. The covariates and nc = 3 are the same as the gating call.

**Model:** the frozen P2 formula (`analysis/p2/p2_model.R`) plus two answer-identity terms:
- `(1|relation:object)`: answer identity within a relation;
- `(1|object first token)`: the answer's first token id across relations, from the model's own tokenizer. It is
  computed with the same call as the frozen `n_answer_tokens`: encode " " + object without special tokens, and take
  the first id.

**Statistic:** the object-controlled fact share, fact / den, where
den = fact + relation:object + first-token + rt + frame + ft + fc/nc + e/nc. This is ICC(1) of the frozen model with
the two object components added to the denominator.

**Interval:** parametric bootMer, 1000 resamples, `use.u = FALSE`, seed 20261121, 95% percentile. This is the frozen
P2 CI method. The interval is MISSING if more than 5% of refits fail.

**Null:** parametric bootstrap, as the frozen P2 fact-share null.
- Fit the model without `(1|fact)`, keeping both object terms.
- Simulate 1000 datasets (seed 20261121) and refit the full model on each.
- p = (1 + #{null ≥ observed}) / (1 + successful refits).

**Order and CPU:**
- Gemma-2-9B first, timed with the ledger; then Mistral-7B-v0.1, under condition (b).
- 3 cores, `nice -n 10`, `prlimit --as=1800000000`, `MALLOC_ARENA_MAX=2`. One heavy job at a time.
- A short pilot (10 resamples, 10 null datasets) on Gemma checks the code and the time per refit. Its output is
  labelled pilot and is never reported as a result.

## Decision rule per model (fixed here)
A model **"shows the object-controlled fact share above zero"** only if all three hold:
1. its status is ok;
2. the 95% interval's lower bound is > 0;
3. the null p is < 0.01. This is the same threshold as the preregistered fact-share test.

Otherwise it **"does not show it"**. Two cases are named separately:
- A **disagreement** (lower bound > 0 but p ≥ 0.01, or the reverse) counts as "does not show it", and both numbers
  are reported.
- A **MISSING** model is reported with its reason.

The null is included because a percentile bootstrap interval of a variance share from a fit with a positive estimate
almost always has a lower bound above 0. On its own, the interval would not answer the skeptic's question.

## How each outcome changes the paper wording (fixed here)
**What every outcome keeps:**
- The preregistered P2R outcome stays cell R1.
- Lg stays verbatim at L2–L5.
- S is used with the answer-identity caveat, under deviation `D-P2R-20261204-S-caveat` (human install).
- The four-family tally is unchanged.

**Where the text goes:**
- All text below is EXPLORATORY and says so in the sentence.
- It goes only in the L3 replication paragraph, after the amendment section 6 refit, and in the Limitations, where
  stated.
- Every number enters through `paper/numbers.tex` (`scripts/make_numbers.py`).
- Amendment 5(c) ("Nothing else") and section 6 do not provide for this text. Adding it to the paper is a human
  decision at G6, recorded as a deviation. If the human declines, the result stays in `reports/` only.

**Placeholders:**
- `<x> [<lo>, <hi>]` is the object-controlled fact share with its interval.
- `<p>` is the null p, written "≤ 0.001" at the 1/1001 floor.
- `<X>` / `<Y>` are model macros.

| outcome | L3 (after the section 6 refit) | other locations |
|---|---|---|
| **Both models show it** | "In an exploratory analysis that was not preregistered, adding random intercepts for the answer within each relation and for the answer's first token, the fact share on correctly answered prompts remained above zero in both \GemmaTwoNineB{} (<x> [<lo>, <hi>], null $p$ <p>) and \MistralSevenB{} (<x> [<lo>, <hi>], null $p$ <p>)." | none |
| **One model shows it** (X yes, Y no) | "In an exploratory analysis that was not preregistered, adding random intercepts for the answer within each relation and for the answer's first token, the fact share on correctly answered prompts remained above zero in <X> (<x> [<lo>, <hi>], null $p$ <p>), but this analysis did not show it above zero in <Y> (<x> [<lo>, <hi>], null $p$ <p>)." | Limitations, one added sentence: "In one of the two replication models, an exploratory analysis did not show a fact share above zero once answer identity was modelled (Section~\ref{sec:p2})." |
| **Neither model shows it** | "In an exploratory analysis that was not preregistered, adding random intercepts for the answer within each relation and for the answer's first token, the fact share on correctly answered prompts was not shown above zero in either \GemmaTwoNineB{} (<x> [<lo>, <hi>], null $p$ <p>) or \MistralSevenB{} (<x> [<lo>, <hi>], null $p$ <p>); in these models the replicated fact share is not shown to go beyond answer-token identity." | Limitations, one added sentence: "In both replication models, an exploratory analysis did not show a fact share above zero once answer identity was modelled (Section~\ref{sec:p2})." Claude will also propose, but not apply, a matching clause for the abstract. That would be a further deviation and is a human decision. |

**Special cases:**
- **Disagreement:** the sentence for "does not show it" names both numbers: "the interval excluded zero but the null
  test did not (null $p$ <p>)", or the reverse.
- **MISSING:** "could not be estimated (<reason>)", in place of the numbers. The model counts as "does not show it".
- **Mistral not run** (condition (b) stop, human decision pending): only Gemma's result is reported, as "one model
  tested". No sentence speaks for Mistral.

**What no outcome allows:**
- No outcome changes a preregistered sentence, the R1 cell, the tally, or the P2 sentences about Llama and OLMo.
- A "does not show it" is never worded as "the fact share is zero" or "there is no fact-level depth".
