---
name: interrogate
description: Adversarial review where independent passes try to break a change or design; only findings proven by a real run survive.
disable-model-invocation: true
---

# Interrogate

Try to break a change or design. A finding survives only when a run proves it. Report findings; do not apply fixes.

## 1. Frame

The scope is what the user names; otherwise it is the branch diff from merge-base through the working tree. Restate the intent in plain words from the user's message, commits, and PR description. Ask the user if the intent is unclear.

## 2. Fan out

When the host supports subagents, spawn 2+ independent adversaries in fresh contexts (using isolated worktrees and different models when available; copy uncommitted changes into each worktree). Otherwise run a dedicated adversarial pass in the current context. Give each adversary the scope, the intent, and this brief:

> Break this change. Prove each finding with a run against the real code—a failing test, a repro script, or command output that shows the wrong behavior. For a design or plan, run a prototype or probe the current tree. Keep repros isolated. Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run, including style, naming, structure, and risks that require a future change to matter. No findings is a valid result.

## 3. Verify

Re-run each candidate finding's command against the real tree. Keep a finding only when the output reproduces the failure and the failure breaks the stated intent. Drop the rest. Merge findings that share a root cause.

## Output

- **Intent:** the restatement.
- **Findings:** for each verified finding, the command, its output, how it breaks the intent, and which adversaries found it. Write `No verified findings.` when none survive.
- **Dropped:** count of dropped findings and why.
