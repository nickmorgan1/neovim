---
name: no-comment
description: Delete unnecessary comments, fix flagged workarounds and suppressions, and encode claimed constraints in code.
disable-model-invocation: true
---

# No comment

Remove non-essential comments, fix the underlying workarounds or suppressions they hide, and replace valid constraint comments with code-level checks.

When the host supports subagents and this session authored the changes, delegate this skill to a fresh-context subagent so you do not defend comments or workarounds you just wrote.

## Scope

Use caller-named files or diff. Otherwise use the current diff against the base branch (default `main`), including the working tree. Stay inside this scope.

## Keep list

Only these comments survive. Delete everything else (narration, banners, commented-out code, workaround justifications). When uncertain whether a keep clause applies, delete the comment—never shorten a bad comment into a briefer alibi.

- Legal or license headers.
- Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot change, proven true today on a live path.
- `// prettier-ignore`, and lint suppressions only when the rule itself is faulty, pedantic, or style-only.
- Doc comments defining a public API contract.
- Issue or RFC links explaining a constraint code cannot express.

## Classification rules

- **Surprises in our own code:** Delete the comment and flag the symbol to reshape (rename, extract, type, or restructure so the behavior is obvious without prose).
- **Suppressions (`eslint-disable`, `@ts-ignore`, `@ts-expect-error`, etc.):** Check the rule. If it catches real bugs or protects correctness or safety, remove the suppression and flag the underlying symbol to fix.
- **Claimed constraints (`IMPORTANT`, `do not remove`, `do not change wording`, `too risky`, `fine for now`, `talk to X before changing`, long justifications):** Read nearby code, trace the named symbol or call, and check git history (or run `/why`) before deciding.
  - Proven external constraint we cannot change → keep.
  - Refuted or still ambiguous after tracing → delete.
  - Real internal constraint → queue for encoding in step 3.

## Workflow

1. **Audit and delete.** Classify every comment and suppression in scope against the keep list and rules above. Delete all non-qualifying comments and list every symbol flagged for refactoring or constraint encoding.
2. **Fix flagged symbols.**
   - Apply trivial fixes directly (delete dead paths, drop unused parameters, use the real API, rename or extract).
   - If any fix requires reshaping code, sketch the minimal design first, then implement.
   - Land the smallest in-scope root-cause fix. Never bolt on symptom guards or widen scope; if the root cause is out of scope, land the smallest in-scope fix and report the rest open.
3. **Encode valid internal constraints.** For each real internal constraint comment, propose the cheapest in-scope enforcement (type, runtime assertion, test, or lint rule) and wait for approval (unless pre-approved). If approved, add and verify the check, then delete the comment. Otherwise delete the comment and report the constraint open.
4. **Report.** List touched files, deletion count, kept comments (with keep-list reason), refactors landed, constraints encoded or left open, and any out-of-scope root causes.
