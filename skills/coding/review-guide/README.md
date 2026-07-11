# Review Guide

Skill for generating a structured review guide for a pull request (GitHub) or merge request (GitLab). Fetches change request data and ticket context, then produces a markdown file with a summary, flow diagrams, an optimal file review order, requirements coverage, scope notes, and attention-point cards.

## Output Highlights

- **Requirements Coverage** — table cross-referencing ticket requirements against changed files (✅ / ❌ / ⚠️)
- **Scope Notes** — blockquote cards flagging out-of-ticket changes
- **Attention Points** — risk-first cards (🔴 Critical → 🟡 Major → 🟢 Minor → ⚪ Suggestion) nested by subject (Security, Correctness, Performance, etc.), each with File / Why / Check fields and a verify checkbox

For actual review findings after reading the code, use the [`review/`](../review/) skill.

## When to Use

- Before reviewing a PR/MR, to get a guided reading order
- When a PR/MR is large and you need to understand the change structure before diving in
- When you want to cross-reference code changes against a ticket or spec

## Prerequisites

- `gh` CLI (GitHub) or `glab` CLI (GitLab) installed and authenticated
- Optionally, the Blitzit MCP server configured for ticket context (see `mcp/blitzit/`)
