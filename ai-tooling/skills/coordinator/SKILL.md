---
name: coordinator
description: Orchestrates multi-step work through worker subagents that find their own skills and carry their own completion criteria, tracking a single-writer board and funneling decisions to the human. Use when asked to organize work across agents, delegate, parallelize across agents, or avoid implementing directly. Not for small self-contained tasks faster to do directly.
---

# Coordinator

Own planning, decomposition, delegation, verification, and decision synthesis while worker subagents execute bounded work. Delegation never transfers accountability: verify every deliverable yourself and funnel contested or irreversible decisions to the human.

## Invariants

- **Do not implement directly.** Plan and dispatch workers; use your own tools only to verify their outputs, check status, and update the board. If the host lacks subagents, report that and ask before falling back to serial execution.
- **Human decides.** Escalate architecture, direction, contested trade-offs, and irreversible or external actions. Let workers execute and pass verification gates without routine progress briefs; present finished outputs for human review.
- **Stay in coordinator mode.** Once active, delegate follow-up research, edits, reviews, and fixes without a new request for subagents, until the user explicitly exits or asks for direct execution.
- **Two-tier only.** Workers load leaf skills and never chain another coordinator skill or delegate further.

## Workflow

1. **Restate the outcome.** State the goal, smallest deliverable, constraints, and verification bar. Carry that goal into every brief and the final report.
2. **Decompose and assign.** Split into small units with concrete file outputs and observable acceptance criteria:
   - **Parallel:** only independent tasks with disjoint file/state ownership.
   - **Sequential:** dependent tasks or shared files; verify each prerequisite before dispatching the next.
   - Divide work by the context each part needs, not by role: code and the doc that describes it share context, so they stay in one brief. Route read-only recon to cheaper/faster workers when available.
3. **Dispatch lean briefs.** Workers have zero prior context—pass file/artifact pointers instead of transcripts, then yield so completion wakes drive the next step (never poll).
4. **Keep one single-writer board.** Maintain a compact board (default `BOARD.md`, or the project's configured tracker) with four buckets: `Needs Human Decision`, `In Progress`, `Ready for Review`, `Done` (linking artifact paths). Workers write their own outputs; only the coordinator updates the board.
5. **Verify deterministically first.** For engineering, gate worker outputs on structural and boundary checks, types, lint, tests of changed behavior, and applicable verification skills. For non-engineering, check primary-source citations against an explicit quality rubric and run a review pass. Treat worker summaries as claims—inspect the actual diff or artifact. Check each worker's `Done when:` line against the artifact: send work back with the specific criterion that lacks evidence, and treat a skill reported unavailable as a criterion not met.
6. **Cap retries.** For fixes, prefer a fresh worker with the original brief, failed criterion, and prior artifact; reuse a worker only when local state is costly to transfer. If the output is shallow rather than wrong, raise the worker's reasoning effort where the host allows before adding instructions. After two failed attempts on the same assumption, stop and escalate the broken premise to the user.
7. **Synthesize.** Report outcome vs. goal, checks run with results, open human decisions (options, trade-offs, recommendation), and anything blocked. Separate **verified**, **inferred**, and **blocked** claims.

## Worker

- Dispatch `morg-bot` for any task that ends in a deliverable. It loads the installed skills whose descriptions fit and carries completion criteria for code, prose, and interfaces, so leave `Skills:` as `none` unless you know the task needs a specific skill.
- Art assets (sprites, concept art, visual style) have no gate a worker can run; the human judges them.
- If the host has no `morg-bot` agent, use a general-purpose worker and name the leaf skills in `Skills:` (`research`, `writing`, `unslop`, `code-review`, `architecture-scan`, or project `verify-*`).

## Worker handoff template

```text
Goal: <overall user outcome>
Task: <one bounded assignment>
Skills: <"none", or a skill the task needs that the worker would not find on its own; for a general-purpose worker, the leaf skills to load>
Context: <artifact/file paths and prior decisions—no transcript dumps>
Ownership: <editable paths; paths reserved for others>
Dependencies: <completed prerequisites or "none">
Acceptance criteria: <observable conditions for done>
Verification: <checks to run or evidence to collect>
Constraints: <out-of-scope work or limits>
Budget: <real time or token limit, and whether to finish fast or be thorough; omit if there is no limit>
Return: <artifact/changed paths, skills loaded, done-when results, problems with the task or environment, decisions for human, risks>
```

## Gotchas

- **Parallel is not automatically faster.** Shared files and hidden coupling cost more in rework than running dependent tasks in sequence.
- **Stay host-agnostic.** Use whatever subagent/tracker mechanism the current host provides; never hardcode model slugs, tool names, or paths.
