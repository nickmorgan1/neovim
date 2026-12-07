---
name: writing
description: Drafts and edits human-facing writing—technical docs, RFCs, product specs, proposals, presentations, runbooks, PR descriptions, commit messages, emails, chat messages, and status updates. Use when writing or revising prose for humans to make it direct, accurate, structured, and free of filler. Do not use for dedicated AI-slop audits or de-AI passes (use unslop), agent-consumed docs like SKILL.md or AGENTS.md, or product UI copy.
---

Write clear, direct, fact-preserving prose for human readers. Match structure and density to the format rather than applying one rigid template.

## Core rules

Apply these to every format:

- **Never invent specifics.** Use only numbers, examples, causal claims, quotes, and first-person experience present in the source or verified directly. When something is unknown or assumed, separate known facts from uncertainty, mark hypotheticals explicitly, or cut the claim.
- **Edit with a light hand.** When revising an existing draft, read it end to end first. Preserve the author's voice, cadence, real uncertainty, and intentional style; fix only what hurts clarity or accuracy. A supplied writing sample overrides generic style defaults (never factual integrity).
- **Keep literal text intact.** Leave direct quotes, code blocks, commands, file paths, frontmatter, and link targets unchanged unless the user explicitly asks to edit them.
- **Lead with the answer.** Put the conclusion, decision, or ask first, followed by supporting detail.
- **Prefer plain, active prose.** Use concrete verbs, unambiguous pronouns (repeat the noun when "it", "this", or "which" could refer to two things), one name per concept, and condition before instruction ("To reset the cache, run…").
- **Match structure to density.** Use tables for comparisons or ownership and bullet lists for parallel items. Keep most paragraphs short (2–4 sentences), but keep longer sentences or denser paragraphs when breaking them up would obscure a technical argument.
- **Skip filler and hype.** Cut throat-clearing openers, summary restatements, inflated adjectives, and unnecessary hedging ("it's worth noting", "simply", "seamlessly").

## Format rules

### Technical docs (README, RFC, runbook, guide)

- **Pick one Diátaxis mode per document** so readers are not forced to sift reference facts out of a narrative:
  - *Tutorial:* learning by doing, guided start to finish.
  - *How-to:* steps to complete a specific task.
  - *Reference:* concise facts, parameters, and contracts.
  - *Explanation:* architecture, trade-offs, and why it works this way.
- **Ground every reference.** Use real symbol names, file paths, config keys, and commands. Explain a domain term or named pattern the first time it appears if the target reader may not know it.
- **Run a reader test on substantial docs.** Ask what the target reader needs to decide or do, then check whether someone with only the finished document could answer those questions without guessing. Fix hidden assumptions and ambiguous steps before finishing.

### PR descriptions and commit messages

- **Tie prose to the actual diff.** Inspect the net diff (and any repo PR template) before writing. Commit messages describe the staged change, not the conversation's intent.
- **Explain why before what.** Lead with the problem or goal, then summarize the key changes concisely so a reviewer can orient in under a minute.
- **Keep evidence real.** Link CI runs, logs, or benchmarks instead of pasting raw dumps, and omit "Tested: …" claims unless actual verification ran. Preserve meaningful existing content when updating a PR description.

### Comms (email, chat, status updates)

- **Tune density to the channel.** Keep chat messages tight and scannable; keep emails short with the ask or answer at the top; use tables for status updates (workstream, status, owner, blocker, next step).
- **Make coordination explicit.** State who owns each next step, what decision is needed, and any deadline or dependency.

## Gotchas

- **Fabricated concreteness:** tightening a vague sentence by inventing a metric, root cause, or anecdote is worse than leaving a flagged gap.
- **Over-editing voice:** mechanically enforcing short sentences, zero dashes, or choppy fragments flattens technical explanation and erases the author's voice.
- **Mixed doc modes:** combining tutorial steps, API reference tables, and design rationale in one unstructured page makes every reader hunt.
- **Stale PR/commit prose:** summarizing what you planned to build instead of what the diff actually changes misleads reviewers.
