---
name: retro
description: Mine a session or repo history for recurring friction and mistakes, then harden code, checks, or skills.
disable-model-invocation: true
---

# Retro

Turn recurring friction and repeated mistakes into durable improvements—starting with mechanical fixes in the repo, and updating skills or agent docs only when checks cannot catch the issue.

## 1. Gather evidence

Inspect the target scope:
- **Session reflection:** review the current session for corrections, dead ends, tool/workflow friction, and repeated misunderstandings.
- **Repo hardening:** inspect recent `git log`, reverts, PR review comments, workaround comments, and existing agent instruction files (`AGENTS.md`, `CLAUDE.md`, skills).

Group findings into concrete mistake or friction classes. Cite specific evidence (turns, commits, files, or review threads) for each class; a repo-level class counts once it has happened twice or caused a material failure.

## 2. Classify each fix at the highest mechanical level

Assign every class to the strongest level that works:

1. **Structure or boundary:** give state one owner, hide internals so the wrong import fails, replace hand-synced lists with one source of truth, or delete dead/legacy paths agents copy.
2. **Types, lint, or CI check:** make invalid state unrepresentable in types, or add a lint/check whose error message names the replacement. If the bad pattern already exists broadly, fail on new occurrences.
3. **Regression test:** add a focused behavioral test proven to fail on the old mistake and pass after the fix.
4. **Skill or agent doc (last resort, judgment calls only):** apply `writing-for-agents`—keep edits minimal, positive, and non-duplicative. Drop an existing rule once a mechanical check replaces it.

## 3. Propose and get approval

Present each proposed change grouped by level with:
- **Class & evidence:** what went wrong and where.
- **Level & why:** chosen level and why a higher mechanical level does not fit.
- **Exact change:** file, check, or skill edit proposed.

Ask the user to sort proposals into **Accept**, **Reject**, or **Backlog** before editing skills or repo rules.

## 4. Apply and prove

Apply only accepted items (one logical commit per class when committing):
- Prove every new lint, type constraint, or test fails on a real past violation before passing on the fixed code.
- Validate modified skills (frontmatter, links, no duplicate rules) before finishing.

Done when every accepted item is verified (mechanical checks proven red-then-green; skill edits validated) and rejected/backlog items are left untouched.
