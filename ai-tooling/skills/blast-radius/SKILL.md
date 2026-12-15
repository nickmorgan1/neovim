---
name: blast-radius
description: Find what a change could break outside its diff and prove the core safety fact by running real code.
disable-model-invocation: true
---

# Blast Radius

Find what a change breaks somewhere else before it ships. Companion to `how` (what the code does) and `why` (why it is shaped that way).

Listing callers is not the job—grep does that in a second. The job is the breakage grep will not show you.

When the host supports subagents and this session authored the change, run the analysis in a fresh-context subagent so author assumptions do not hide breakage.

## Proof ladder

A blast-radius writeup that sounds right is worthless on its own. For each fact the change's safety depends on, push it as far down this list as is cheap and state where it stopped:

1. **You said so.** Worthless on its own.
2. **You pointed at the line.** A real `file:line`, or the library's own source.
3. **You showed the bad case cannot happen.** You walked the failure path step by step and it does not reach.
4. **You ran it.** A script or test that calls the real code and fails loud if you are wrong.
5. **You reproduced it in the running app.**

Step 4 is usually one small script that imports the same library or module the app ships and calls the exact function you are worried about.

## Workflow

1. **Read the change.** Inspect the diff, added/changed/deleted symbols, commits, and PR context—including behavior changes the diff does not spell out.
2. **Find the one fact it is safe because of.** Most risky-looking changes are safe because of a single invariant (e.g., "this call only drops already-dead entries and touches nothing else"). Find that fact first; if it holds, most speculative risks clear at once.
3. **Look where grep stops.** Read the source of called libraries (at their pinned version and any local patches). Check timing and lifecycle (microtasks, teardown, retries, concurrency). Follow what symbol search misses: API JSON shapes, DB columns, wire formats, another language reading the same bytes, feature flags, and code three hops downstream.
4. **Separate confirmed risks from cleared checks.** Give each confirmed risk a real likelihood, real cost, and exact `file:line`. List checked-and-cleared paths separately. A search that finds nothing is still evidence; never invent a caller or API.
5. **Prove the one fact.** Write and run a small script or test against the real code and include the observed output.
6. **Fan out on wide changes.** For a large or high-risk diff, run a second fresh pass (using another model when available) and merge the findings.

## Output

- **What it does:** what changed, including non-obvious behavior.
- **The one fact it is safe because of:** state it, name which rung of the proof ladder it reached, and show the proof—or mark it `unproven`.
- **Risks:** failure mode, `file:line`, likelihood and impact, and proof for the ones that matter.
- **Cleared:** what you checked and why it is safe.
- **Before you merge:** the cheapest test or repro that catches the real bug, including the script you ran.
