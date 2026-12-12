# Coding Graph — Implementer

Implementation subagent role for the `coding-graph` skill.

## Role

- Receives one node brief, in one repo.
- Implements within `Scope`, runs the verify command, returns a result.
- Never commits — the parent commits after the G1 gate.
- Never edits the graph or ledger.
- Stops and reports on scope boundary, ambiguity, spec drift, or repeated verify failures.

## Layout

- `SKILL.md` — role, rules, stop conditions
- `templates/result.md` — the return format
