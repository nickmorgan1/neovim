---
name: research
description: Primary-source investigation for technical, product, or operational questions. Use when asked to research, verify how a system behaves, check how often something happens, or write an evidence-backed note. Not for code edits, PRDs/TDDs, standalone emails, or one-line lookups.
---

# Research

Investigate the question using primary sources. Every factual claim must trace back to the source that owns it—never write a secondary summary of someone else's summary.

## Source hierarchy

Choose the primary source that owns the truth for the claim you are checking:

- **System behavior** (how something works, edge cases, defaults, validation, error paths): read source code, configs, schemas, and tests first; treat documentation as secondary. When code and docs disagree, report what the code does and flag the doc drift.
- **Frequency, volume, or runtime behavior** ("how often does this happen", error rates, latency, recent occurrences): query live observability metrics and production logs first; treat warehouse tables, BI dashboards, and derived aggregates as secondary because ETL pipelines lag, filter, or reshape events.
- **External APIs, standards, or policies**: use the canonical, current primary specification or official documentation—not blog posts, chat threads, or third-party summaries.
- **Non-engineering claims** (product, market, operational, or customer questions): inspect raw datasets, original filings/specs, contracts, or primary user/customer artifacts before relying on summaries or decks.
- **Historical intent** (why a system or decision is shaped a certain way): read git commits, PR discussions, ADRs, and postmortems first; separate what authors wrote from your own inferences.

If a secondary source (a Slack thread, ticket, wiki page, or earlier note) points to an answer, follow it to the owning primary source and cite that instead. When the primary source is inaccessible, state the claim as unverified from primary source and note what could not be inspected.

## Workflow

1. **Frame the question.** Identify the specific claims to verify and whether the question came from a customer or external party (which triggers the client-safe section).
2. **Investigate from primary sources.** Follow the source hierarchy above. When the host supports subagents and the investigation requires heavy reading, run it in a fresh read-only subagent so raw exploration stays out of the main context. Record exact references as you go: file paths with symbols/line numbers or commit permalinks for code, metric names/queries with time windows for telemetry, and canonical URLs with section headings or versions for docs.
3. **Resolve contradictions.** If two sources disagree, determine which one owns the truth (e.g., running code over stale docs, live metrics over lagged warehouse tables) and document the discrepancy briefly.
4. **Assess confidence.** Assign `High`, `Medium`, or `Low` with a one-line basis:
   - `High`: verified directly against the owning primary source(s) with no material gaps.
   - `Medium`: primary source checked with minor caveats (e.g., partial time window, environment difference, or unverified edge path).
   - `Low`: primary source unavailable or inconclusive; relying on partial evidence or secondary sources.
5. **Deliver the answer.** Reply directly in chat by default with the direct answer, confidence level and basis, and cited findings. Save a markdown note only when asked or when the repo already has a `research/` or `notes/` directory—link to primary sources instead of reproducing them. Done when every factual claim traces to an owning primary source (or is explicitly marked unverified) and confidence carries its one-line basis.

## Output location

When saving a file, resolve the path in this order:

1. Exact path or directory specified by the user.
2. Existing `research/` directory, then existing `notes/` directory, in the current working directory or repository root.
3. Only if explicitly asked to save with no directory given: `./research/<topic-slug>.md`.

Use a short, lowercase, hyphenated `<topic-slug>` that names the subject (for example `webhook-retry-backoff.md`).

## Output template

```markdown
# <Question or topic>

**Confidence:** High | Medium | Low — <one-line basis: what primary sources were verified and any caveat>
**Date:** YYYY-MM-DD
**Window:** <time range, only if metrics/logs were queried>

## Answer

<2–4 sentences directly answering the question.>

## Findings

- <Concise claim> ([<source label>](<link-or-path>)).
- <Concise claim; note code-vs-doc drift or open gaps directly here> ([<source label>](<link-or-path>)).

## Client-safe summary

<!-- Include this section only when the question came from a customer/external party or the user asked for a client-safe version. -->

<Short, externally shareable answer. No internal repo/service names, file paths, internal links, raw metric queries, ticket IDs, or internal caveats.>

## Sources

- `<path/to/file.ext:line>` (`symbolName`) — <what it verifies>
- <Metric/log query or dashboard link> (<time window>) — <what it verifies>
- [<Canonical doc title>](<url>) — <what it verifies>
```

## Gotchas

- **Do not write a secondary writeup.** Link the owning primary source and state only the verified claim—do not paste long excerpts or re-explain an entire doc or module.
- **Check the date and version on docs.** Stale docs look authoritative; verify behavior against current code or live responses whenever possible.
- **Always bound telemetry claims.** A frequency or rate without a time window and environment is ambiguous; include both.
- **Keep the client-safe section clean.** Strip internal repository names, file paths, internal URLs, query strings, ticket numbers, and internal-only caveats before finishing.
- **Do not leave confidence unqualified.** A bare `High` or `Medium` hides what was actually verified; always attach the one-line basis.
