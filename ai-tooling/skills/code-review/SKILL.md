---
name: code-review
description: Code review for a PR, branch, commit range, or local diff. Use when asked to review or check code changes. Not for adversarial proof-by-run reviews (interrogate), downstream safety proofs (blast-radius), whole-repo audits (architecture-scan), or implementing fixes.
---

# Code Review

Review a bounded code change and report only verified, actionable findings. Keep review axes separate so a strong finding on one axis never hides a gap on another.

## Workflow

1. **Pin the diff.** Resolve the exact base ref and changed files (`git merge-base <base> HEAD` plus relevant working-tree/untracked files). Stop and ask if the ref is invalid or the diff is empty.
2. **Gather inputs.**
   - **Spec:** Check PR description, commits, linked tickets, or `docs/` / `specs/`. Without a spec, flag ambiguity as a question rather than inventing requirements.
   - **Repo standards:** Read `AGENTS.md`, `CODING_STANDARDS.md`, `CONTRIBUTING.md`, and linter configs. Documented standards override heuristics; skip anything CI already enforces.
   - **Deterministic gates:** Note lint, typecheck, test, and project `verify-*` results (or what did not run) so review focuses on what tools cannot decide.
3. **Trace in context.** Read the diff first, then trace changed behavior into direct callers, error paths, data flows, and tests.
4. **Cover each review lens.** Review in a fresh reviewer context when the host supports one, because a reviewer that has seen the author's reasoning tends to accept it. One fresh reviewer covers all lenses by default. Split lenses across several reviewers only when the diff is too large for one context, because each extra reviewer re-reads the same diff:
   - **Requirements & correctness:** Missing/partial requirements, scope creep, logic bugs, broken invariants, edge cases, regressions.
   - **Reliability & tests:** Unhandled error paths, compatibility breaks, and whether tests exercise the changed behavior.
   - **Security (conditional):** Run when the diff touches auth, trust boundaries, input parsing, secrets, persistence, external calls, or financial/state-critical logic—or when requested.
   - **Standards & design:** Hard violations of documented repo standards, plus heuristic smells (duplicated logic, feature envy, primitive obsession, shotgun surgery, speculative generality) framed as judgment calls.
5. **Verify and filter.** Re-check every candidate against callers and tests. For `high` or `critical` correctness or security findings, attempt a minimal repro command or targeted test when cheap, and tag the finding `reproduced` or `static inspection`. Drop speculation, style preferences, duplicates, tool-enforced issues, and untouched legacy debt unless the patch worsens or depends on it.
6. **Report by axis.** Never collapse axes into one ranked list. For repeatable defects, recommend prevention in order: structure or boundary, types or lint, a regression test proven to fail on old code, then a skill or written rule last. Done when every reported finding cites `path:line`, mechanism, and proof level (`reproduced` or `static inspection`), and every checked axis is accounted for.

## Severity and confidence

Keep **severity** (impact) separate from **confidence** (evidence):
- **Severity:** `critical` (exploitable security flaw, data loss, outage), `high` (broken requirement, bug, regression), `medium` (bounded defect, missing edge case, hard standard violation), `low` (limited impact or high-signal smell).
- **Confidence:** `high` (proven in diff/callers), `medium` (strong evidence with a minor assumption). Drop `low`-confidence guesses unless a critical security risk needs a verification question.

## Output template

```markdown
# Code Review: <branch, PR, or range>

**Scope:** <base..head, file count> | **Spec:** <source or "none"> | **Gates:** <lint/type/test/verify or "not run"> | **Limits:** <uninspected context>

## Requirements & Correctness
- **[<severity> | <confidence> | reproduced|static] <title>** — `<path:line>`
  <Evidence and concrete impact.>
  **Fix:** <smallest change; for repeatable defects, add prevention from step 6>

## Security <!-- omit if not applicable -->
## Reliability & Tests
## Standards & Design <!-- separate hard standard violations from smells ("possible ...") -->

## Summary
- Requirements & Correctness / Security / Reliability & Tests / Standards & Design: <counts and worst issue per axis>
```

For small diffs with 0–2 findings, report them directly without empty template sections; for full multi-axis reviews, write `None.` for any axis with no verified findings rather than inventing nits.

## Gotchas

- **Smells and missing tests are not bugs by themselves.** State the concrete failure mode or maintenance cost; otherwise drop the comment.
- **Confidence never replaces evidence.** Every finding requires a file, line, and mechanism.
