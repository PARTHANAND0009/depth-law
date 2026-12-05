# D-P2R-20261205-exploratory-additions: EXPLORATORY P2R text in the paper (written by Claude; installed by the human)

**Status:** deviation from amendment `prereg/amendments/A_P2R_new_families.md` section 5(c) ("Nothing else") and
section 7 (paper changes only through G6). It is not an amendment. All text it covers is EXPLORATORY, was written
after the P2R gating outputs were seen, and changes no preregistered test, threshold, model, input, sentence or
outcome. The P2R outcome stays cell R1; S (with D-P2R-20261204-S-caveat), Lg, the tally and fixed edits (i)–(iv) are
unchanged.

**Human decision** (2026-12-05): "Object-controlled result: approved for the paper as a deviation (not an
amendment), labelled EXPLORATORY wherever it appears. Main text: the pre-fixed INTERPRETATION.md sentence with
numbers, plus the answer-identity shares for both models, stating that answer identity is the larger component in
Mistral. Abstract: at most one clause, explicitly marked exploratory, after the caveated sentence S."

**Pre-commitment.** Method, decision rule and the sentence for each outcome were fixed in
`results/P2Rexpl/INTERPRETATION.md` and committed with the code in f83abf4, before any fit. Outcome under that file:
both models show it (`reports/p2r/EXPLORATORY_objnull_RESULTS.md`; ledger runs "EXPLORATORY P2R object-controlled
fact share: … FULL", commits af5d9f5 and 769d71e).

## Text covered (every number enters through `paper/numbers.tex`, macros `explPr*`)

| # | location | text | source of the wording |
|---|---|---|---|
| 1 | L3 paragraph, after the section 6 refit sentence | "In an exploratory analysis that was not preregistered, adding random intercepts for the answer within each relation and for the answer's first token, the fact share on correctly answered prompts remained above zero in both \GemmaTwoNineB{} (0.248 [0.148, 0.343], null $p \le$ 0.0010) and \MistralSevenB{} (0.125 [0.069, 0.188], null $p \le$ 0.0010)." | INTERPRETATION.md row "Both models show it", verbatim; `<p>` at the 1/1001 floor written "≤" as that file says (macro value 0.0010) |
| 2 | L3, next sentence | "In this \expl analysis the two answer-identity terms take 0.156 [0.042, 0.280] of the within-relation variance in \GemmaTwoNineB{} and 0.382 [0.270, 0.487] in \MistralSevenB; in \MistralSevenB{} answer identity is the larger component, above the remaining fact share (point estimates)." | human decision 2026-12-05; not pre-fixed |
| 3 | Appendix "Preregistered replication: sensitivities", paragraph "Agreement interval (EXPLORATORY)" | a percentile bootstrap over facts for the H3 agreement $\rho$ between Gemma-2-9B and Mistral-7B-v0.1; "no interval was preregistered for this estimate" | `reports/p2r/RESULTS.md` H3 EXPLORATORY line (claim-auditor response) |
| 4 | Appendix, Deviations list | three items: D-P2R analysis environment, D-P2R abstract wording, D-P2R exploratory additions | the installed records |

The numbers in rows 1–2 are copied here only to identify the text; the paper reads them from `paper/numbers.tex`.

## Abstract
**No clause is added.** With S-caveat the abstract has 197 words by the whitespace count of 5(c); the ACL limit is
200, so a clause has at most 3 words, which cannot say "exploratory" and the result. A longer clause needs words cut
elsewhere in the abstract, outside 5(c) locations; that is a further human decision and is not covered here. Options
for the human (not applied):
- (A) no clause (this record);
- (B) a clause of ≤ 3 words: Claude found none that is both accurate and marked exploratory;
- (C) cut ≥ 10 words from the non-P2R abstract text, then append e.g. "; an exploratory object-controlled analysis
  kept it above zero in both" (13 words; 197 + 13 − 10 = 200), which needs a further deviation for the cut.

## Not covered
Any other text about the object-controlled analysis, the Limitations (INTERPRETATION.md adds no Limitations sentence
for this outcome), and any change to preregistered sentences.
