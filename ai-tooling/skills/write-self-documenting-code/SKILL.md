---
name: write-self-documenting-code
description: Use when writing, editing, refactoring, or reviewing code in any language - naming things, deciding whether a comment or docstring belongs, or cleaning up existing comments.
---

# Write Self-Documenting Code

The code is the primary documentation: it is the only description of the system precise enough to trust. The code says **what** and **how**. Comments say **why**.

Code is not clear by default. Clarity is work you do on every change, for a reader who knows the language but not this codebase.

## Make the code say it

When you want a comment to explain what the code does, change the code.

| You want to explain... | Do this |
|---|---|
| what a block does | Extract a function named for its intent |
| what a condition checks | Named boolean or predicate (`is_eligible_for_discount`) |
| what a name holds | Rename it for its role in the domain, with units (`customer_order_total`, `login_window_seconds`) |
| how a case should behave | A test named for the behavior |

Follow the conventions of the codebase you are in over your own style. A construct the team finds hard to read is unclear, however idiomatic.

## What a comment is

A comment states something true that the reader cannot learn from the code:

- **A decision** - why this approach, and what the obvious alternative would break.
- **A constraint from outside the code** - the business rule, contract, or external system behind a value or condition.
- **A workaround** - what is broken, where, and what would let it be removed.
- **A non-obvious case** - the edge case or side effect this line exists to handle.
- **A contract** - on a public interface, what callers need that the name and signature do not carry: exact criteria, units, errors, side effects.

Docstrings are comments. Each sentence in one passes the same test.

**Test:** delete the comment. If a competent reader has lost nothing, leave it deleted.

A comment that needs a paragraph to explain *how* is a signal to simplify the code underneath it.

## Reasons arrive with the task

When a ticket, user, or reviewer gives you the reason behind a rule, write that reason at the line it governs. The conversation will not be there for the next reader.

## When editing

- Why-comments travel with their code through every move and extraction.
- A comment your change makes false is updated or deleted in the same change. A stale comment misleads more than a missing one.
