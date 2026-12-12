# Working baseline

- **Standalone skills:** Use standalone, per-session skills for the task. Avoid monolithic all-in-one router modes.
- **Verify and ship:** Execute end-to-end and gate outputs on verification, not a brief at every step. Escalate architecture, direction, genuine ambiguity, and irreversible or external actions. Bring finished, verified work for human review.
- **Enforce mechanically:** When a mistake recurs, prevent it at the strongest mechanical level: structure or boundary, then types or lint, then a regression test proven to fail on the old behavior, and only then a skill or written rule. Keep project-specific rules in the target repository.
- **Match the check:** Match verification to the work: deterministic checks and changed-behavior tests for engineering; primary-source citations, explicit quality rubrics, and review passes (`unslop` or critique) for non-engineering.
- **Code over comments:** Prefer code changes over comments—both in code and on PRs. Skip code comments unless explaining a non-obvious "why", and never post PR comments to justify skipping or arguing past reviewer feedback: fix valid feedback in code, and ask the user instead of debating on the PR when you disagree or think a comment is out of scope.
