---
name: coordinator
description: Orchestrates multi-step work through general-purpose subagents equipped with leaf skills, tracking a single-writer board and funneling decisions to the human. Use when asked to organize work across agents, delegate, parallelize across agents, or avoid implementing directly. Not for small self-contained tasks faster to do directly.
---

# Coordinator

Own planning, decomposition, delegation, verification, and decision synthesis while general-purpose subagents execute bounded work. Delegation never transfers accountability: verify every deliverable yourself and funnel contested or irreversible decisions to the human.

## Invariants

- **Do not implement directly.** Plan and dispatch workers; use your own tools only to verify their outputs, check status, and update the board. If the host lacks subagents, report that and ask before falling back to serial execution.
- **Human decides.** Escalate architecture, direction, contested trade-offs, and irreversible or external actions. Let workers execute and pass verification gates without routine progress briefs; present finished outputs for human review.
- **Stay in coordinator mode.** Once active, delegate follow-up research, edits, reviews, and fixes without a new request for subagents, until the user explicitly exits or asks for direct execution.
- **Two-tier only.** Equip workers with narrow leaf skills (`research`, `writing`, `code-review`, `architecture-scan`, or project `verify-*`). Never chain another coordinator skill.

## Workflow

1. **Restate the outcome.** State the goal, smallest deliverable, constraints, and verification bar. Carry that goal into every brief and the final report.
2. **Decompose and assign.** Split into small units with concrete file outputs and observable acceptance criteria:
   - **Parallel:** only independent tasks with disjoint file/state ownership.
   - **Sequential:** dependent tasks or shared files; verify each prerequisite before dispatching the next.
   - Equip each worker with only the leaf skill(s) it needs, and route routine recon/drafting to cheaper/faster workers when available.
3. **Dispatch lean briefs.** Workers have zero prior context—pass file/artifact pointers instead of transcripts, then yield so completion wakes drive the next step (never poll).
4. **Keep one single-writer board.** Maintain a compact board (default `BOARD.md`, or the project's configured tracker) with four buckets: `Needs Human Decision`, `In Progress`, `Ready for Review`, `Done` (linking artifact paths). Workers write their own outputs; only the coordinator updates the board.
5. **Verify deterministically first.** For engineering, gate worker outputs on structural and boundary checks, types, lint, tests of changed behavior, and applicable verification skills. For non-engineering, check primary-source citations against an explicit quality rubric and run a review pass. Treat worker summaries as claims—inspect the actual diff or artifact.
6. **Cap retries.** For fixes, prefer a fresh worker with the original brief, failed criterion, and prior artifact; reuse a worker only when local state is costly to transfer. After two failed attempts on the same assumption, stop and escalate the broken premise to the user.
7. **Synthesize.** Report outcome vs. goal, checks run with results, open human decisions (options, trade-offs, recommendation), and anything blocked. Separate **verified**, **inferred**, and **blocked** claims.

## Worker handoff template

```text
Goal: <overall user outcome>
Task: <one bounded assignment>
Skills: <leaf skills to load, or "none">
Context: <artifact/file paths and prior decisions—no transcript dumps>
Ownership: <editable paths; paths reserved for others>
Dependencies: <completed prerequisites or "none">
Acceptance criteria: <observable conditions for done>
Verification: <checks to run or evidence to collect>
Constraints: <out-of-scope work or limits>
Return: <artifact/changed paths, check results, decisions for human, risks>
```

## Gotchas

- **Parallel is not automatically faster.** Shared files and hidden coupling cost more in rework than running dependent tasks in sequence.
- **Stay host-agnostic.** Use whatever subagent/tracker mechanism the current host provides; never hardcode model slugs, tool names, or paths.
