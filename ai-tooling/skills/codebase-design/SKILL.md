---
name: codebase-design
description: Shared vocabulary and principles for designing deep modules. Use when designing or improving a module's interface, deciding seam placement, making code more testable, or when another skill needs deep-module terminology.
---

# Codebase Design

Design **deep modules**: substantial behavior behind a small interface, placed at a clean seam, testable through that interface. Aim for leverage for callers, locality for maintainers, and testability for everyone.

## Glossary

Use these terms consistently—avoid drifting into "component", "service", "API", or "boundary":

- **Module:** anything with an interface and an implementation (a function, class, package, or slice).
- **Interface:** everything a caller must know to use the module correctly—types, invariants, ordering constraints, error modes, required config, and performance characteristics.
- **Implementation:** the code inside a module. Use **Adapter** when the seam is the topic; **Implementation** otherwise.
- **Depth:** leverage at the interface—how much behavior a caller or test exercises per unit of interface it must learn.
- **Seam:** a place where behavior can be altered without editing in that place; the location where a module's interface lives.
- **Adapter:** a concrete implementation that satisfies an interface at a seam.
- **Leverage:** what callers get from depth—more capability per unit of interface learned, paying back across callers and tests.
- **Locality:** what maintainers get from depth—change, bugs, knowledge, and verification concentrate in one place.

## Principles

- **Depth is a property of the interface, not the implementation.** A deep module can be composed internally of small, swappable parts behind internal seams without exposing them in its external interface.
- **The deletion test.** Imagine deleting the module. If complexity vanishes, it was a pass-through. If complexity scatters across callers, it is earning its keep.
- **The interface is the test surface.** Callers and tests cross the same seam. Needing to test past the interface signals the wrong shape.
- **One adapter is a hypothetical seam; two adapters is a real one.** Do not add a seam unless something actually varies across it (e.g., production + test).
- **Design for testability:** accept dependencies rather than constructing them internally, return values instead of mutating external state when practical, and keep the interface surface small (fewer methods, simpler params).

## Going deeper

- **Deepening a cluster given its dependencies:** see [DEEPENING.md](DEEPENING.md) for dependency categories, seam discipline, and replace-don't-layer testing.
- **Exploring alternative interfaces:** see [DESIGN-IT-TWICE.md](DESIGN-IT-TWICE.md) for the parallel subagent pattern comparing radically different interface shapes.
