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
| what a value means | Named constant, with units in the name (`LOGIN_WINDOW_SECONDS`) |
| what a condition checks | Named boolean or predicate (`is_eligible_for_discount`) |
| what a variable holds | Rename it for its role in the domain (`customer_order_total`, not `x`) |
| what goes in or comes out | Types, and parameter names that carry meaning |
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

## Example

```python
# Before
def proc(d, t):
    r = []
    for x in d:
        # check balance and status
        if x[2] > t and x[3] != 1:
            # workaround: upstream returns epoch millis for pre-2019 accounts
            ts = x[1] / 1000 if x[1] > 10**11 else x[1]
            if time.time() - ts < 86400 * 30:
                r.append((x[0], ts))
    return r

# After
STATUS_SUSPENDED = 1
RECENT_LOGIN_WINDOW_SECONDS = 30 * 24 * 60 * 60
# Upstream returns epoch millis for accounts created before the 2019
# migration. Anything larger than this cannot be a timestamp in seconds.
MAX_PLAUSIBLE_EPOCH_SECONDS = 10**11

def to_epoch_seconds(timestamp):
    if timestamp > MAX_PLAUSIBLE_EPOCH_SECONDS:
        return timestamp / 1000
    return timestamp

def select_reminder_recipients(accounts, min_balance_cents):
    now = time.time()
    recipients = []
    for account_id, last_login, balance_cents, status in accounts:
        is_active = status != STATUS_SUSPENDED
        last_login_seconds = to_epoch_seconds(last_login)
        logged_in_recently = now - last_login_seconds < RECENT_LOGIN_WINDOW_SECONDS
        if is_active and balance_cents > min_balance_cents and logged_in_recently:
            recipients.append((account_id, last_login_seconds))
    return recipients
```

The "check balance and status" comment became names. The workaround comment stayed, because no name can say why millis show up.
