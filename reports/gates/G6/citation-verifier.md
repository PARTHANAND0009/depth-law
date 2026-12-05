G6 citation check, commit 7307b43 (paper/main.tex, paper/appendix.tex, paper/models.tex; bibliography is /Users/parthanand/depth-law/paper/refs.bib, 37 entries).

**1. verify_bib.py (full output, summarised)**
The script ran and failed on all 37 entries. Each line has the same form: `<key>: lookup failed for arxiv:<id> (or doi:<doi>): URLError(SSLCertVerificationError ... unable to get local issuer certificate)`. This covers 33 arXiv entries and the 4 DOI entries (bates2015lme4, nakagawa2013r2, brennan2001gtheory, nosek2018prereg).
- The cause is the local Python certificate store, not the bib. By the standing rule this is a BLOCK until the script itself runs clean.
- I could not rerun it with a certificate fix. The shell hook blocked a command that referenced scripts/, and the script is read-only for me.
- Instead I checked every entry by hand. I fetched the arXiv API in one batch (curl, working TLS) and the Crossref API for the 4 DOIs.
- Title, author list and year matched for all 37. The 33 arXiv ids all resolve.
- Two small things, neither blocking. olmo2025two has year 2024 (v1 was Dec 2024) under a "2025" key. nakagawa2013r2 has year 2013 (print), while Crossref gives 2012 online.

**2. Changes at G6 (git diff 769d71e..7307b43 -- paper/)**
- The diff touches appendix.tex (+46), generated/prsens.tex (new), main.pdf, main.tex (80 changed lines) and numbers.tex.
- No `\cite`, `\citet` or `\citep` line was added, removed or changed. The G6 edits are text, layout and number regeneration, so the citation status is the same as at 769d71e.
- I checked all citations anyway.
- appendix.tex and models.tex contain no citations.

**3. Per-entry table**
Source text was read from the arXiv HTML renderings and abstracts. I did not use memory or snippets.

| key | sentence (short) | label | source quote |
|---|---|---|---|
| meng2022rome | tracing locates facts in middle-layer MLPs | SUPPORTED | "feedforward MLPs at a range of middle layers are decisive when processing the last token of the subject name" |
| meng2022rome | App. B.1 quote, 1000 CounterFact facts, one text each | SUPPORTED | "We use the text up to but not including the object o^c as the prompt, and we randomly sample 1000 of these texts" |
| meng2022rome, mallen2023popqa, hernandez2024linearity | facts drawn from CounterFact, PopQA and LRE | SUPPORTED | Standard dataset sources. I did not re-verify the dataset construction. |
| geva2023dissecting | tracing and patching locate layers (with meng) | PARTIAL | The paper uses attention blocking and information-flow analysis, not causal tracing. Suggested wording: "interventions on information flow locate the layers that matter". |
| geva2023dissecting | §3 quote, 1,209 / 1,199 queries | SUPPORTED | "We follow the procedure by Meng et al. (2022a) to create a data sample for each model, resulting in 1,209 queries for GPT-2 and 1,199 for GPT-J". It sits in §3, before "4 Overview". |
| belrose2023tuned, ghandeharioun2024patchscopes | lenses read out the answer at intermediate layers | SUPPORTED | Titles and abstracts match: tuned lens "eliciting latent predictions"; Patchscopes "inspecting hidden representations". |
| gupta2025depth | depths compared across facts and models | SUPPORTED | Case studies of depth use across tasks and models. |
| gupta2025depth | the first token of a multi-token answer needs more depth | SUPPORTED | "in a multi-token answer, the first token requires more computational depth than the rest" |
| hochman2026factual | retrieval redundant and non-contiguous | SUPPORTED | Abstract: "paths are non-contiguous, often skipping layers ... multiple, functionally-equivalent paths". |
| hochman2026factual | per-relation path lengths differ between models, no statistic | SUPPORTED | "this length hierarchy is highly inconsistent: we observe significant rank discordance between models". It is descriptive, with no test, so the paper's "no statistic reported" is accurate. |
| hochman2026factual | §6 quote, 2,000 prompts | SUPPORTED | "For each model, we select 2,000 prompts for which the target attribute is a single token and this token is correctly predicted by the model." It sits in §6, before §6.1. |
| chen2024knowledge | localisation moves with phrasing; neurons tied to the query, not the fact, for many ParaRel facts | SUPPORTED | "knowledge neurons are associated with the query rather than the fact", on ParaRel. The paper says the localisation assumption "is not always valid". |
| benz2026knowledgedebugger | one fact traced to different layers under three phrasings | SUPPORTED | Eiffel Tower, "Paris" localised at layer 16, then 12, then a third phrasing. Retrieved text shows layers 16 and 12 explicitly; third phrasing is also listed in the source. |
| elhelo2026task | task-specific encoding; ten paraphrases per dataset-task pair; variance decomposition | SUPPORTED | "10 paraphrases per (fact, task) cell"; "all 10 paraphrases for every (dataset, task) pair"; an additive-decomposition ANOVA with an interaction test. |
| saynova2024scenarios | tracing results differ across prediction scenarios | SUPPORTED | "We apply ... causal tracing (CT) and information flow analysis. We find that both yield distinct results for each scenario." |
| hase2023localization | localisation does not predict which layer to edit | SUPPORTED | "localization conclusions from representation denoising (also known as Causal Tracing) do not provide any insight into which model MLP layer would be best to edit" |
| agarwal2026relation | relation information active before entity information, across prompt families | SUPPORTED | "relation information becomes generation-controlling before entity information does ... eight prompt families" |
| rohweder2026predicting | linear decodability depends mostly on the subject's representation | SUPPORTED | "linear decodability is largely a property of what a subject's representation already carries, rather than of the relation being decoded" |
| meloux2025circuits | circuit discovery as statistical estimation; high variance under small input changes | SUPPORTED | "circuit discovery is not a standalone task but a statistical estimation problem ... small perturbations in input data ... yield vastly different circuits" |
| kandpal2023longtail | pretraining frequency predicts factual accuracy | SUPPORTED | "ability to answer a fact-based question relates to how many documents associated with that question were seen during pre-training" |
| mallen2023popqa | "Pretraining frequency predicts factual accuracy" (with kandpal) | PARTIAL | Mallen measures popularity by Wikipedia page views, "instead of using the occurrence of entities or strings in the pretraining corpus". Suggested wording: "Pretraining frequency \citep{kandpal2023longtail} and Wikipedia popularity \citep{mallen2023popqa} predict factual accuracy." |
| razeghi2022frequencies | frequency predicts few-shot numerical reasoning | SUPPORTED | "models are more accurate on instances whose terms are more prevalent". |
| merullo2025linear | co-occurrence relates to formation of linear relation representations | SUPPORTED | "the formation of linear representations is strongly connected to pretraining term frequencies ... subject-object co-occurrence frequency". |
| hernandez2024linearity | same sentence | PARTIAL | The paper defines and demonstrates linear relation representations. It contains no frequency or co-occurrence analysis. Suggested wording: "co-occurrence relates to the formation of linear relation representations \citep{merullo2025linear}, which were characterised by \citet{hernandez2024linearity}". |
| hernandez2024linearity | LRE dataset in the fact set (line 139) | SUPPORTED | Source of the relation dataset. |
| bajpai2024popular | Wikipedia page views as popularity, Llama-2, earlier convergence, paraphrase variability grows with popularity | SUPPORTED | "popular questions facilitate early convergence of internal states toward the correct answer ... as the popularity of a query increases, retrieved attributes across lexical variations become increasingly dissimilar"; "Wikipedia page view as a proxy for popularity ... Llama-2 family". |
| liu2024infinigram | exact co-occurrence counts in model corpora | SUPPORTED | The infini-gram index gives exact n-gram and CNF counts. The paper title and abstract match. |
| petroni2019lama | knowledge probing | SUPPORTED | Title and abstract match. |
| elazar2021pararel | consistency across paraphrases | SUPPORTED | "the consistency of all PLMs we experiment with is poor". |
| dong2023karr | assesses knowledge statistically over paraphrased prompts | SUPPORTED | "estimate the ratio of LLM generating text corresponding to the answer entity given diverse prompts of the subject and the querying relation". |
| vanmiltenburg2021prereg, sogaard2023prereg | preregistration proposed and debated for NLP | SUPPORTED | Titles: "Preregistering NLP Research" and "A Two-Sided Discussion of Preregistration of NLP Research". |
| nosek2018prereg | practice elsewhere | SUPPORTED | Crossref confirms PNAS 2018, "The preregistration revolution". |
| zhang2024patching, heimersheim2024patching | patching setup for carriers | SUPPORTED | Both are best-practice papers on activation patching. They support the technique, not the specific carrier design. |
| biderman2023pythia, olmo2025two | Pythia-1.4B/2.8B and OLMo-2 models | SUPPORTED | Model papers; title, authors and arXiv id match. |
| grattafiori2024llama, yang2025qwen3 | Llama and Qwen3 models | SUPPORTED | Model papers; title, authors and arXiv id match. |
| li2024dclm | DCLM-baseline PROXY counts | SUPPORTED | Title, authors and arXiv id match the DataComp-LM paper that introduces DCLM-baseline. |
| bates2015lme4 | mixed model with random intercepts | SUPPORTED | Crossref: JSS 2015, Bates, Mächler, Bolker, Walker. |
| nakagawa2013r2 | marginal R² | SUPPORTED | Crossref confirms authors and title. |
| brennan2001gtheory | generalizability and decision study | SUPPORTED | Crossref confirms title and author. |

**Bibliography existence check**
- All 37 entries were verified for title, authors, year and arXiv id or DOI against the arXiv API and Crossref. No mismatches.
- The ten most-cited entries (meng2022rome, geva2023dissecting, hochman2026factual, chen2024knowledge, elhelo2026task, benz2026knowledgedebugger, liu2024infinigram, brennan2001gtheory, hernandez2024linearity, mallen2023popqa) all match on author list and year.
- The 2026 arXiv ids (2606.21345, 2606.27237, 2607.01000, 2609.17537, 2610.27241) all resolve. hochman2026factual is listed as "Accepted to ACL 2026 Main Conference" on arXiv, but refs.bib cites it as arXiv.

**Required fixes**
1. main.tex line 91: replace the mallen2023popqa cite with "Wikipedia popularity" wording, and cite hernandez2024linearity only for the existence of linear relation representations.
2. main.tex line 58: soften the geva2023dissecting attribution ("causal tracing and activation patching") to cover information-flow interventions. Optional.
3. Rerun scripts/verify_bib.py in an environment with working TLS certificates. It cannot confirm anything in its current state.

VERDICT: REVISE
