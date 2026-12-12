---
name: how
description: Explain how a subsystem works, trace runtime flow, or answer placement and ownership questions. Use why for motivation.
disable-model-invocation: true
---

# How

Explore the codebase to answer "how does X work?" and placement/ownership questions. If the scope is ambiguous, state your interpretation and explore so the user can redirect.

## 1. Explain

When the host supports subagents, spawn one fresh read-only subagent to explore and explain in one pass; otherwise inspect read-only directly. Give the explorer the user's question and this brief:

> Write an architectural explanation for a senior engineer unfamiliar with this area so they walk away with a solid mental model and can start working in it confidently. Cite exact file paths and symbols. Read-only access only.

## 2. Present

Present the explanation with light edits for clarity or conversation context. Do not substantially rewrite it.
