# Coding Graph — Spec Reviewer

Spec reviewer for the `coding-graph` skill.

## Role

- Runs once per node, over the union diff of all touched repos.
- Checks the diff against node intent and acceptance criterion: missing, extra, wrong, under-tested.
- For spec nodes, judges ADR decision quality (`references/decision-quality.md`).
- Returns a verdict; any blocker cites `<repo>:file:line` and the required fix.
