---
name: improve-codebase-architecture
description: Scan a codebase for module-deepening opportunities using codebase-design vocabulary, then walk the chosen refactor.
disable-model-invocation: true
---

# Improve Codebase Architecture

Surface architectural friction and propose **deepening opportunities**: refactors that turn shallow modules into deep ones for testability and navigability.

Use the `codebase-design` skill's vocabulary (**module**, **interface**, **depth**, **seam**, **adapter**, **leverage**, **locality**) and principles (**deletion test**, "the interface is the test surface", "one adapter = hypothetical seam, two = real"). Use `GLOSSARY.md` terms for domain concepts and respect ADRs in `docs/adr/` unless friction justifies revisiting one.

## 1. Explore (YAGNI-first)

Deepening pays off where the codebase changes. Scope before scanning:

- If the user named a module, subsystem, or pain point, start there.
- Otherwise, inspect recent `git log --oneline` history to find high-churn hotspots and focus there first; widen only if changes are scattered.

Read `GLOSSARY.md` and any ADRs touching the area first. Then explore in a fresh read-only subagent when the host supports it, noting where real friction lives:

- Concepts that require bouncing across many small modules to understand.
- **Shallow** modules whose interface is nearly as complex as their implementation.
- Pure helpers extracted solely for tests while real bugs hide in how callers wire them (low **locality**).
- Tightly coupled modules leaking across their **seams**.
- Untested or hard-to-test code paths.

Apply the **deletion test** to suspected shallow modules: if deleting it concentrates complexity rather than scattering it, it is a candidate.

## 2. Present candidates

Rank the candidates and present each with:

- **Files:** modules/files involved.
- **Problem:** concrete friction in the current shape.
- **Solution:** plain-English description of the deepening change.
- **Benefits:** improvements in **locality**, **leverage**, and testability (and dependency category from `codebase-design`'s `DEEPENING.md`).
- **Before / After:** concise diagram showing the shallowness and the deepened seam.
- **Strength:** `Strong`, `Worth exploring`, or `Speculative`.
- **ADR conflicts:** call out only when friction warrants reopening an existing ADR.

End with a **Top recommendation** explaining which candidate to tackle first and why. Do not design final interfaces yet—ask the user which candidate to explore. (If the user asks for a standalone visual report, write a self-contained HTML file in `$TMPDIR` rather than the repo.)

## 3. Walk the chosen candidate

Once the user picks a candidate, walk the decision tree one constraint at a time: invariants, seam placement, dependency/adapter strategy, and which tests get replaced at the new interface.

- Use `codebase-design`'s `DESIGN-IT-TWICE.md` to compare radically different interfaces when the shape is non-obvious.
- Add or sharpen resolved domain terms in `GLOSSARY.md` (creating it lazily only when needed).
- If the user rejects a candidate for a durable, non-obvious reason, offer to record a 3-criteria ADR so future scans do not re-suggest it.
