---
name: no-prose
description: Audits agent-facing prose (AGENTS.md, CLAUDE.md, rules, skills, and repo docs) to shrink context size by deleting derivable filler, replacing enforceable rules with types, lints, tests, or hooks, and keeping only irreducible judgment calls. Use for /no-prose, trimming AGENTS.md or CLAUDE.md, cutting repo context bloat, or turning written rules into mechanical checks. Do not use for human-facing docs (use writing), AI-slop edits (use unslop), or research notes (use research).
---

# No prose

Always-on instructions cost context tokens on every turn and fail silently when ignored. Replace enforceable agent-facing prose with deterministic checks and keep only concise judgment calls checks cannot catch.

When the host supports subagents and this session authored the docs—or when auditing multiple files—run the audit in a fresh-context subagent.

## Enforcement hierarchy

Move each claim as far up this ladder as the repo's toolchain allows:

1. **Delete** — false or stale claims, rules existing tooling already enforces, and facts derivable from code, configs, build scripts, or directory layout.
2. **Types and code** — make invalid states unrepresentable with types, schemas, typed APIs, or runtime assertions.
3. **Lint and formatter rules** — enforce style, banned patterns, and import boundaries; every new rule's error message must name the allowed alternative so agents can self-correct without prose.
4. **Tests and structural checks** — enforce behavioral contracts, invariants, and architectural constraints.
5. **Scripts, hooks, and CI** — turn repeatable workflow reminders (codegen, formatting, pre-commit checks) into executable automation.
6. **Scoped context** — move subsystem- or task-specific judgment calls out of always-on root files into skills, path-scoped rules, or subdirectory `AGENTS.md` files (cut filler there too).
7. **Root prose (last resort)** — keep only short, globally relevant traps, environment gotchas, or operational and security guardrails.

## Workflow

Default to enforcing and editing; when asked to audit or plan only, stop after the report without modifying files.

1. **Inventory.** Default to the repo root or caller-named paths: find `AGENTS.md`, `CLAUDE.md`, `.cursor/rules/**`, `.claude/**`, skills, and agent-facing docs. For multi-file audits, record byte sizes before and after.
2. **Verify and classify each claim** (not whole files) against actual code and tool configs—confirm a linter or CI check actually runs before treating a rule as enforced. Tag each claim using the hierarchy above.
3. **Enforce, verify, then delete.** Implement mechanical checks in scope, confirm each fails on a real violation and passes on clean code, then delete the replaced prose completely—duplicate prose beside a working check wastes tokens and drifts. Keep operational, security, and risk guardrails until real enforcing code passes verification.
4. **Prune and relocate.** Delete dead/derivable lines, move scoped guidance out of root files, and tighten survivors to short imperatives.
5. **Report.** List before/after byte sizes (multi-file audits), checks added (paths and verification), prose deleted or relocated, and surviving root lines with why each cannot be mechanized. If substantial prose still survives with uncertain value, recommend ablation testing rather than keeping it on faith.

## Gotchas

- **Over-mechanizing judgment calls:** Brittle regex lints for fuzzy design taste create false positives and workarounds; keep genuine judgment calls concise in scoped prose.
- **Ceremony on small audits:** Skip byte-count tables and ablation recommendations when reviewing a single short file whose only survivors are concise guardrails.
