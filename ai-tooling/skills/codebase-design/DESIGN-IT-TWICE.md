# Design It Twice

When exploring alternative interfaces for a chosen deepening candidate, compare multiple radically different shapes before committing. Uses the vocabulary in [SKILL.md](SKILL.md): **module**, **interface**, **seam**, **adapter**, **leverage**.

## Workflow

1. **Frame the problem space.** Write a concise brief covering:
   - Constraints any new interface must satisfy.
   - Dependencies and their categories (see [DEEPENING.md](DEEPENING.md)).
   - A rough illustrative sketch to ground the constraints (not a final proposal).
2. **Generate 3+ radically different designs.** When the host supports parallel subagents, spawn 3+ fresh subagents with the technical brief, [SKILL.md](SKILL.md) vocabulary, and any `GLOSSARY.md` terms, assigning each a distinct constraint:
   - Minimize the interface (1–3 entry points max; maximize leverage per entry point).
   - Maximize flexibility and extension.
   - Optimize for the most common caller (make the default case trivial).
   - Design around ports & adapters for cross-seam dependencies (when applicable).

   Each design specifies: (1) interface (types, methods, params, invariants, ordering, error modes), (2) caller usage example, (3) what the implementation hides behind the seam, (4) dependency/adapter strategy, and (5) trade-offs.
3. **Compare and recommend.** Present the designs sequentially, compare them on **depth**, **locality**, and **seam placement**, and give a clear recommendation (or hybrid) with rationale.
