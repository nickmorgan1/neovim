---
name: create-verification-skill
description: Build or maintain a project-local verification skill (`verify-*`) for feature QA or invariant checks.
disable-model-invocation: true
---

# Create Verification Skill

Create a reusable project-local skill that verifies changes with fresh evidence instead of assumptions. Put repeatable check logic in executable scripts or tests, and keep the generated `SKILL.md` as a thin runner and evidence contract.

## Mode & destination

- **Functional user verification (default):** For UI, CLI, API, persistence, permissions, or integration flows. Generates `verify-<app>` (or `verify-<feature>`).
- **Invariant / formal verification:** For high-risk state machines, concurrency, event ordering, or safety properties. Generates `verify-<property>` using the cheapest tractable tool (property-based/generated-input tests first, then model checking like TLA+, then proof assistants only when needed).
- **Both:** Keep functional and invariant skills separate (or in distinct reference files) so neither bloats the other.

Place the generated skill in the repo's existing local skills directory (`.pi/skills/`, `.claude/skills/`, `.cursor/skills/`, or `.agents/skills/`; default `.agents/skills/`).

## Functional verification workflow

1. **Inspect the surface.** Find build/start commands, a real user-visible readiness signal (not just a `200 OK` health check), the driving harness (browser CLI/Playwright, CLI runner, HTTP client), isolation/seed data, and evidence paths. Fix a broken build first.
2. **Write `<skills-dir>/verify-<app>/SKILL.md`** with concrete repo paths/commands (no placeholders) and six sections:
   - `Launch`: exact start command + readiness check proving the app accepts real user actions.
   - `Doctor`: fast preflight checks (ports, env, credentials, seed state, harness).
   - `Drive`: how to run user journeys through the harness, plus what dry-run modes skip.
   - `Evidence`: required proof (screenshots, logs, traces, exit codes) and output path.
   - `Cleanup`: stop only PIDs/temp state created by this run; never delete captured evidence.
   - `Report`: require fresh runs after the latest edit, observed results, and what was not tested.
3. **Seed `features/`.** Create `features/README.md` indexing the top 3–5 flows, and `features/<slug>.md` per flow with: `Sub-features`, `How to get to it (user POV)`, `Driving it with <harness>`, and `Gotchas`.
4. **Prove it works.** Run the skill end-to-end from a clean state, inspect captured evidence, verify scoped cleanup, and fix any rough edges.

## Invariant / formal verification workflow

1. **Pick one high-risk property** where bugs are costly and example-based tests miss edge cases.
2. **Write `<skills-dir>/verify-<property>/SKILL.md`** with: concrete run commands and paths, covered files/functions + current commit hash (for drift detection), and plain-language property, bounds, assumptions, and uncovered gaps.
3. **Prove sensitivity.** Introduce a deliberate scratch bug that violates the property, run the skill to confirm it fails with a clear counterexample, then revert the scratch change and re-run to confirm it passes. Leave product code untouched.

## Maintain an existing verification skill

When updating an existing `verify-*` skill after code or UI changes:
1. **Diff against reality.** Read the skill and each `features/*.md` against current source/routes (fan out read-only readers per feature doc when the host supports it) to find stale commands, selectors, or journeys.
2. **Run one live pass.** Execute the skill end-to-end from a clean state to catch runtime drift static reads miss.
3. **Scope edits tightly.** Edit only files inside the `verify-*` skill directory; never touch product code. Report the outcome as `clean`, `changed` (with what was updated), or `blocked` (with what could not be verified).

## Report contract (embed in generated skill)

```markdown
# Verification report
- **Target:** <feature or property>
- **Checks run:** `<exact command>` — pass | fail (exit code)
- **Evidence:** <paths to screenshots, logs, traces, or counterexamples>
- **Not verified:** <missing preconditions, bounds, or skipped paths>
- **Supported claim:** <what the fresh evidence proves>
```

## Gotchas

- **Keep the intended journey when seed data is missing.** Document the missing precondition under `Gotchas` instead of weakening coverage.
- **Unverified checks can be vacuously green.** An invariant check that never failed on a broken variant has not proven it catches the defect class.
