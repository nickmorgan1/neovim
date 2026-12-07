---
name: architecture-scan
description: Audits a codebase or subsystem for module boundaries, coupling, state ownership, dead code, and domain model drift, and recommends the smallest design fix. Use for architecture audits, boundary/coupling scans, domain modeling, or planning structural changes. Not for PR diffs (code-review) or implementing refactors.
---

# Architecture Scan

Inspect read-only first, ground every finding in code and dependency evidence, and recommend the smallest design change that resolves real friction. Treat architectural rules as heuristics, not laws. An audit request never authorizes refactoring code.

## Workflow

1. **Bound the scope.** Identify languages, entry points, module layout, dependency manifests, and existing architecture docs, glossaries, or ADRs. Confirm the target subsystem before scanning a large repo.
2. **Map the system.** Trace key execution and data flows: module responsibilities, dependency direction, state ownership, persistence boundaries, and external interfaces. Separate observed facts from inferred intent.
3. **Check structural health.** Look for concrete friction and run static dependency/import checks when available (noting blind spots like dynamic imports or reflection):
   - Multiple owners for the same state, or multiple paths for the same operation.
   - Wide interfaces exposing internals, dependency cycles, or inverted layers.
   - Duplicated policy, oversized central modules, or concentrated change surface.
   - Dead code, unused exports, and legacy APIs that future agents will copy.
4. **Check the domain model.** Read any existing `GLOSSARY.md` / `GLOSSARY-MAP.md` first:
   - Flag overloaded or conflicting terms instead of silently renaming them.
   - Test key workflows with concrete scenarios to expose lifecycle ownership and invariants.
   - Trace where each invariant is enforced, whether callers can bypass it, and whether it can move from runtime checks/comments into types or constructors.
5. **Prioritize by change impact.** Cite exact paths, symbols, or dependency edges with impact and confidence; rank by engineering risk, not abstract purity.
6. **Recommend the smallest useful fix.** Prefer narrower interfaces, clearer state owners, or dead-code removal over adding layers, DDD ceremony, or new services. Prefer deterministic enforcement (type constraint, lint rule, import-boundary check) over prose rules in `AGENTS.md`. For substantial or contested changes, sketch **two** distinct shapes (types, signatures, boundaries) and explain why one wins.
7. **Propose durable docs selectively.** Update a glossary only for resolved domain terms (no implementation details). Propose an ADR only when all three hold: hard to reverse, surprising without context, and a real trade-off. Never create empty files.

## Output template

```markdown
# Architecture Scan: <repo or subsystem>

**Scope:** <paths/modules> | **Tools:** <checks run> | **Limits:** <unscanned areas or blind spots>

## System map
- **<Module>** (`<path>`) — <responsibility; owns <state>; depends on <deps>>

## Findings
- **[<severity> | <confidence>] <title>** — `<path>` (`<symbol>`)
  **Evidence:** <dependency, bypass path, or ownership conflict> | **Impact:** <change risk> | **Smallest fix:** <focused change or automated rule>

## Domain model & invariants
- **Terminology drift / Invariants & bypasses / Open boundary questions**

## Design alternatives <!-- two structural sketches only for substantial/contested changes -->
## Prioritized next steps
## Documentation proposals <!-- only resolved glossary terms or 3-criteria ADRs -->
```

## Gotchas

- **Directories are not bounded contexts.** Confirm boundaries through state ownership, dependency edges, and domain language—not folder names.
- **Type names do not prove invariants.** Trace runtime construction, mutation, and persistence paths for bypasses.
- **Repeated workarounds signal a boundary flaw.** Redesign the boundary instead of documenting workarounds.
