---
name: writing-for-agents
description: Authoring or pruning agent documents. Use when creating or editing skills (SKILL.md), AGENTS.md, CLAUDE.md, or agent rules. Not for human-facing prose (writing, unslop).
---

# Writing for Agents

Reference for authoring and pruning any document an agent consumes: skills (`SKILL.md`), `AGENTS.md`, `CLAUDE.md`, rules, and linked docs.

## 1. Enforce in structure before writing prose

Before adding or keeping any rule, classify it:
1. **Restates code, types, configs, or scripts** → delete it. Treat the environment (`--help`, types, package scripts) as the source of truth; cache only unwritten conventions or expensive gotchas.
2. **Mechanically enforceable** → replace it with a type, typed API, lint (whose error names the replacement), or test. Verify the check fails on a real violation, then delete the prose completely.
3. **Irreducible judgment or operational guardrail** → keep the shortest survivor. Never delete an operational, runtime, or security guardrail until real enforcing code exists and passes verification.

Keep always-on root files (`AGENTS.md`, `CLAUDE.md`) limited to universal survivors that checks cannot catch. Move task-specific judgment into on-demand skills.

## 2. Treat `description` and doc links as context pointers

A skill's `description` and a doc link in `AGENTS.md` are the same object: an always-loaded **context pointer** that costs tokens on every turn. Prune pointers harder than bodies.

- **Two jobs only:** state what the material is, and list the distinct **branches** (cases) that should trigger loading it.
- **Front-load leading words:** put the exact terms the user prompts with at the start.
- **One trigger per branch:** collapse synonym stacks that restate the same intent.
- **Cut what the body already says:** do not summarize workflow steps or output formats in `description`.
- **Name boundaries when skills overlap:** add a short `Not for ... (<other-skill>)` clause to stop mis-triggering.
- **Sharpen before inlining:** if an agent misses a referenced doc, tighten the pointer wording first; inline only if sharpening fails.
- **Pick invocation deliberately:** add `disable-model-invocation: true` for manual-only workflows so their descriptions cost zero context load (replace trigger phrasing with a short human one-liner). Leave model-invoked only when the agent should load the skill unprompted.

## 3. Structure and progressive disclosure

- **Tier information:** (1) inline universal steps, (2) inline universal reference, (3) push branch-specific reference into sibling files (`references/*.md`) behind crisp pointers.
- **Co-locate concepts:** keep a concept's definition, rules, and caveats together rather than scattering them across files.
- **Single source of truth:** delegate to other skills or repo files by path; never restate them.
- **Split only across real boundaries:** split a workflow across hand-offs or fresh-context subagents (e.g., independent review), not inline calls.

## 4. Body craft and pruning

- **Delete when in doubt.** Keep only prose that changes an agent's decision. Cut no-op sentences that restate default model behavior.
- **Imperatives over rationales.** State what to do; skip the "why" unless the rule is confusing without it.
- **Positive framing and leading words.** State the target behavior positively (negations activate the forbidden pattern); pair unavoidable hard prohibitions with the positive target. Reuse compact, high-signal terms instead of verbose restatements.
- **Checkable completion criteria.** End steps on concrete, verifiable done-states so visible later steps do not trigger premature completion.
- **Prune by ablation on large audits.** When auditing multiple docs with questionable surviving prose, test on 1–2 real tasks in fresh isolated runs (with vs. without the prose) and delete anything that does not measurably improve outcomes.

## 5. Validate before finishing

- Frontmatter has valid `name` (matching folder) and trigger-focused `description`; avoid host-specific fields unless required.
- Every referenced file, script, or skill path exists.
- No rule duplicates an existing lint, type, test, or `AGENTS.md` entry.
