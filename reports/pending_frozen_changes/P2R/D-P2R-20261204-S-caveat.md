# D-P2R-20261204-S-caveat: answer-identity caveat in the abstract sentence S (written by Claude; installed by the human)

**Status:** deviation from amendment `prereg/amendments/A_P2R_new_families.md` section 5(c), cell R1, column S. It is not
an amendment: the P2R gating outputs had been seen before this was written (gating call 2026-12-04T13:54:29Z; this
record was drafted 2026-12-04, after the reviews). No threshold, test, model, input or outcome cell changes. The outcome
stays cell R1.

**Human decision** (2026-12-04, after reading `reports/gates/P2R/skeptic.md` and `reports/gates/P2R/claim-auditor.md`):
"Sentence S: add the answer-identity caveat. Draft a deviation record for it (not an amendment)."

**Reason.** Skeptic findings 1–2:
- The fact share that the preregistered test shows above zero includes answer-token identity.
- In the EXPLORATORY refit of amendment section 6, a relation:object term lowers the D1 fact share from 0.408 to 0.246
  (Gemma-2-9B) and from 0.458 to 0.125 (Mistral-7B-v0.1) (`results/P2Rexpl/EXPLORATORY_p2r_object.json`).
- 5(c) already requires "which includes answer-token identity" in every Lg sentence that states a result, but not in S.
  Without the caveat, the abstract sentence S would claim more than Lg.

**Change (one sentence, abstract only).**

| | text |
|---|---|
| S in 5(c), cell R1 (preregistered) | "A preregistered replication, on correctly answered prompts, showed a fact share above zero in both Gemma-2-9B and Mistral-7B-v0.1." |
| S as used (this deviation) | "A preregistered replication, on correctly answered prompts, showed a fact share, which includes answer-token identity, above zero in both Gemma-2-9B and Mistral-7B-v0.1." |

- The added words are the clause 5(c) already prescribes for Lg, copied unchanged.
- In LaTeX the model names are written `\GemmaTwoNineB{}` and `\MistralSevenB{}`, as 5(c) requires.
- **Abstract length:** 197 words. That is 199 at the tag − 24 for the removed last sentence + 22 for S, counted by
  whitespace as in 5(c). This is within the ACL limit of 200.

**Unchanged:**
- the position of S (the abstract's last sentence, replacing the decision-study sentence);
- Lg and its locations L2–L5;
- the L3 paragraph, the four-family tally, and fixed edits (i)–(iv);
- the Limitations sentence;
- the R1 outcome and every other 5(c) rule.

**Not covered by this record:** any paper text about the EXPLORATORY object-controlled fact-share test (human GO
2026-12-04). Amendment 5(c) "Nothing else" and section 6 do not provide for it. Its wording is fixed in advance in
`results/P2Rexpl/INTERPRETATION.md`, committed before any fit. Any paper text from it needs its own human decision at
G6.
