# Deepening

How to deepen a cluster of shallow modules safely, given its dependencies. Uses the vocabulary in [SKILL.md](SKILL.md): **module**, **interface**, **seam**, **adapter**.

## Dependency categories

Classify a candidate's dependencies first; the category determines how the deepened module is tested across its seam.

1. **In-process:** pure computation or in-memory state, no I/O. Always deepenable—merge the modules and test through the new interface directly with no adapter.
2. **Local-substitutable:** dependencies with fast local stand-ins (e.g., embedded DB, in-memory filesystem). Deepen and test with the local stand-in; keep the seam internal rather than adding a port to the external interface.
3. **Remote but owned (Ports & Adapters):** your own services across a network boundary. Define a port at the seam so the deep module owns the logic; inject a transport adapter in production and an in-memory adapter in tests.
4. **True external (Mock):** third-party services you do not control. Inject the external dependency as a port and supply a mock adapter in tests.

## Seam discipline

- **One adapter is a hypothetical seam; two adapters is a real one.** Do not introduce a port unless at least two adapters are justified (typically production + test).
- **Separate internal seams from the external seam.** Do not expose internal seams on the module's interface just to satisfy tests.

## Testing strategy: replace, don't layer

- Delete old unit tests on shallow modules once tests at the deepened module's interface exist.
- Write new tests against observable outcomes through the interface—the **interface is the test surface**.
- Tests should survive internal refactors; if a test breaks when only internals change, it is testing past the interface.
