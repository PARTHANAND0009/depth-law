# Anonymity search and hide list (2026-12-05)

Scope: every tracked file on `master` (code, configs, scripts, runbooks, reports, results, ledger, data), searched
case-insensitively with `git grep -I -i`. Also searched: the branches `origin/gpu-olmo-run`, `origin/p2-gpu-session`
and `origin/p2r-gpu-session`; untracked files (6, all created today, none with hits); and the author fields of the git
history.

## Hide list for anonymous.4open.science
| term | hits on master | where | why |
|---|---|---|---|
| `PARTHANAND0009` | 13 in 9 files | GitHub URLs in runbooks (`reports/p2/GPU_SESSION_RUNBOOK.md`, `reports/p2r/GPU_RUNBOOK_P2R.md`, `MODAL_QUICKSTART.md`, `VM_QUICKSTART.md`), `scripts/p2r_modal.py`, `scripts/p2r_modal_session.sh`, `scripts/p2r_vm_bootstrap.sh`, `reports/S0_S2.md`; also on all three other branches (1, 5, 12 hits) | GitHub username |
| `parthanand` | 2 (`/Users/parthanand` paths) | `PROGRESS.md` line 6, `reports/gates/G6/citation-verifier.md` line 1 (a review, kept verbatim) | macOS user name; hiding it also covers the line above if the tool matches substrings |
| `parthanand67` | 0 | git author email only | safety: Modal workspace name and email user |
| `projectsadak` | 0 | git author email only | safety: email |
| `Parth Anand` | 0 | git author name only | safety: full name |
| `Parth` | 0 as your name (3 hits are other people in `refs.bib`: Parth Parekh, Raparthy, Parthasarathy) | — | do **not** hide: it would corrupt three bibliography author names |

## Searched, not found (0 hits on any branch)
Kellis, Mantis, CSAIL, IIT, Patna, IIT Patna, Emergent Ventures, gmail / any email address, `Mac.lan`, Modal
workspace URLs (`modal.com/apps/...`) or app IDs, GitHub / Hugging Face / Modal tokens, IP addresses.

## Found, but not identifying; do not hide
- **Mor Geva**: 5 hits, all as an author of cited papers (`paper/refs.bib` ×3, `reports/p2/related_work.bib`, one
  citation check). Hiding it would blank cited authors. Hide only if a co-author relationship should not show.
- **MIT**: 29 word hits, all the MIT licence name or the token "mit" in tokenizer vocabularies. Hiding would break
  the licence statements.
- **anand** (alone): 69 hits, all the entity "Dharmananda" in the fact data, plus the PARTHANAND hits above. Do not
  hide plain "anand"; it would corrupt the data.
- **Home paths**: `/home/user`, `/home/ubuntu`, `/root/...`: generic container paths.

## Weaker hints (your call)
- **INR amounts and Jarvislabs**: 99 non-data hits (PROGRESS.md, the P2/P2R preregistrations, budget scripts, the
  `p2_syncdest/` session logs, the deviation records). They show a budget in Indian rupees, not a person. Several
  are in frozen preregistration files and cannot be edited. Hiding `INR` would also hit "INR" in data.
- **Git history** (not in the anonymous mirror, which serves files only): commits by "Parth Anand" with
  `parthanand@Mac.lan`, `parthanand67@gmail.com` and the GitHub noreply address; 1 commit by `YOUR_NAME
  <YOUR_EMAIL>`. Never share the real repository URL during review.
- **Claude**: 430 commits authored by "Claude <noreply@anthropic.com>" and the guard harness text. This
  identifies the tool, not you, and the paper already discloses it.

Minimum hide list to paste: `PARTHANAND0009`, `parthanand`, `parthanand67`, `projectsadak`, `Parth Anand`.
