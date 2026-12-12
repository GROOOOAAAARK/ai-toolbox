# Coding Graph

Run coding work as a graph of nodes with gates — the structure skill for multi-step, multi-repo, multi-agent delivery.

## What it does

- Keeps state in a gitignored ledger (`GRAPH.md`), not a framework.
- Optional `spec` nodes record decisions as ADRs before implementation.
- Dispatches one implementation subagent per repo; they never commit.
- Runs a single one-pass tri-review (spec, security, quality) over all repos.
- Commits only after gates pass, via `coding-atomic-commits`.

## When to use

- Work spans multiple steps, repos, or sessions
- Implementation needs subagents and/or human checkpoints
- A decision must be recorded before implementation

## Layout

- `SKILL.md` — structure, node cycle, gates, routing
- `references/` — `gates.md`, `multi-repo.md`, `spec-node.md`
- `templates/` — `GRAPH.md`, `brief.md`, `verdict.md`, `adr.md`

## Sub-skills

`coding-graph-implement`, `coding-graph-review-spec`, `coding-graph-review-security`, `coding-graph-review-quality`.
