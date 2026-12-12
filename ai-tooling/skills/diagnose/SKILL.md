---
name: diagnose
description: Diagnose a bug by building a tight, red reproduction loop first, then fixing and verifying with a focused regression check.
disable-model-invocation: true
---

# Diagnose

Fix hard bugs by building a fast, reliable **red** feedback loop before changing production code. Never guess-and-patch without reproducing the failure.

## 1. Build a tight red loop

Before touching production code, construct the cheapest repeatable command that fails on the bug and passes when it is fixed. Pick the narrowest loop that reproduces the real failure:

1. **Focused unit/integration test** (preferred when the local test path is cheap).
2. **CLI or fixture command** feeding the failing input directly.
3. **HTTP/curl script** hitting the local server or handler.
4. **Headless browser script** driving the exact UI flow.
5. **Trace or log replay** against captured inputs/events.
6. **Throwaway repro script** importing the real module or library directly.
7. **Fuzz or loop amplification** (run N iterations or vary seeds/concurrency) for intermittent flakes.
8. **`git bisect run`** with the repro script when a regression window is unknown.
9. **Differential loop** comparing broken vs. working versions/configs on the same input.
10. **Human-in-the-loop script** when manual interaction is unavoidable—automate setup and verification around the manual step.

Confirm the loop goes **red** for the right reason before investigating fixes. Redact secrets, tokens, and private customer data from any saved fixtures, logs, or pasted output.

## 2. Isolate the root cause

Use the red loop to test hypotheses quickly: narrow inputs, inspect state at boundaries, and trace the real code path rather than trusting assumptions or stale docs.

## 3. Fix and verify

1. **Make the smallest fix** that resolves the root cause without weakening unrelated contracts.
2. **Re-run the loop** and confirm it turns **green** (for flakes, run enough repetitions to be confident).
3. **Keep a regression test only when it earns its keep:** keep a focused behavioral test when the local test path is cheap and clean. Prefer no new test over a bad test (mock-heavy, coupled to internals, flaky, or requiring heavy infrastructure for a small fix); in that case, report the exact verification command and output instead.
4. **Clean up** any throwaway repro scripts or temporary fixtures before finishing.

Done when the red loop reproduced the bug, the minimal fix turned it green, and either a clean regression test or the verification command/output is recorded.
