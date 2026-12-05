# Responsible NLP checklist: draft answers (ARR, review version)

Drafted from the paper text at the commit that adds this file. Section letters follow the compiled PDF:
1 Introduction, 2 Related work, 3 Measuring readout depth, 4 Study 1, 5 Study 2 (and the preregistered replication),
6 Implications for single-prompt depths, 7 Discussion, 8 Conclusion, Limitations, Ethics statement;
Appendix A Integrity record, B Simulations, C Study 2 sensitivities, D Replication sensitivities,
E Study 1 robustness variants, F Data, licences and release, G Not reported.
Numbers below are the paper's own macros (paper/numbers.tex); none are new.

## A. For every submission
**A1. Did you describe the limitations of your work?** Yes. Limitations section (after Section 8).

**A2. Did you discuss any potential risks of your work?** Yes. Ethics statement: public open-weight models and
facts about public entities; no specific misuse of readout-depth measurements beyond those of interpretability
methods in general.

## B. Did you use or create scientific artifacts? Yes
**B1. Did you cite the creators of artifacts you used?** Yes. Models: Pythia, OLMo-2, Qwen3, Llama-3.1, Gemma-2,
Mistral (Sections 4, 5). Data: CounterFact, PopQA, LRE (Sections 4, 5; Appendix F). Counts: infini-gram and
DCLM-baseline (Sections 4, 5). Statistics: lme4 (Section 4).

**B2. Did you discuss the license or terms for use and/or distribution of any artifacts?** Yes. Appendix F:
PopQA and LRE (MIT); CounterFact (code MIT, data without stated terms, derived from ParaRel and LAMA, CC BY-NC);
infini-gram counts (no stated terms); model output licences (Apache-2.0; Llama licence); our frames, carriers,
curves and code (CC BY and MIT).

**B3. Did you discuss if your use of existing artifacts was consistent with their intended use?** Yes. Appendix F
and the Ethics statement: research use of public models and datasets; where terms were unclear we release
regeneration scripts (CounterFact case identifiers, infini-gram query specification) instead of the data.

**B4. Did you discuss the steps taken to check whether the data contains personally identifying information or
offensive content?** Partially. Ethics statement: facts concern public entities from public datasets and no
personal data was collected. The paper does not describe a separate screen for offensive content.

**B5. Did you provide documentation of the artifacts?** Yes. Frames (Table of frames, Section 5), carriers
(Section 3), sampling rules (Section 5; Appendix F), preregistrations and run ledger (Appendix A).

**B6. Did you report relevant statistics like the number of examples, details of train/test/dev splits?** Yes.
Facts, relations, templates/frames and correct-cell counts per model (Sections 4, 5). No training is done, so
there are no train/dev/test splits.

## C. Did you run computational experiments? Yes
**C1. Did you report the number of parameters in the models used, the total computational budget, and computing
infrastructure?** Yes, partially. Model names with sizes (Sections 4, 5). Ethics statement: GPU inference of about
\cmpGpuMinHr (37) minutes for Study 1 and \cmpGpuMinPTwo (58) minutes for Study 2 on one GPU in fp32, CPU for all
analyses. The replication's platform (Modal containers) is in Appendix A; its GPU time is not stated in the paper.

**C2. Did you discuss the experimental setup, including hyperparameter search and best-found hyperparameter
values?** Yes. Patch, carriers and outcome definitions (Section 3); model specifications, inclusion rules and
decision rules (Sections 4, 5), all preregistered. No hyperparameter search (no training).

**C3. Did you report descriptive statistics about your results (e.g. error bars around results, summary
statistics from sets of experiments), and is it transparent whether you are reporting the max, mean, etc. or
just a single run?** Yes. Bootstrap intervals (relation-cluster bootstrap in Study 1; parametric bootstrap with
\ptNBoot resamples in Study 2, method chosen by a preregistered simulation, Appendix B); fact-share null test;
each model run once (deterministic inference, Section 5).

**C4. If you used existing packages, did you report the implementation, model, and parameter settings used?**
Partially. lme4 (REML) and infini-gram are cited with their settings (Sections 4, 5); the analysis environment
is described in Appendix A. The paper does not list the inference libraries or their versions; the released
repository does.

## D. Did you use human annotators (e.g., crowdworkers) or research with human participants? No
D1–D5: N/A.

## E. Did you use AI assistants (e.g., ChatGPT, Copilot) in your research, coding, or writing? Yes
**E1. Did you include information about your use of AI assistants?** Yes. Ethics statement ("Use of AI
assistants"): experiments, analysis code and drafting were done with Claude Code agents under the preregistrations
and a guard harness (Appendix A); claims were checked at human gates; the authors are responsible for all content.
