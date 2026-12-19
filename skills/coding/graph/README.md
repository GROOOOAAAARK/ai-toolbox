# Coding Graph

Runs a plan as a graph of nodes with gates: fresh implementer per node per repo, one-pass tri-review over the union diff of all repos, spec drift routed back for human re-acceptance, commits after gates. Ported with local deltas (spec nodes/ADRs, tri-review, multi-repo, commit-after-gates).

## Source

Ported from [`obra/superpowers`](https://github.com/obra/superpowers) — `skills/subagent-driven-development` at `522986dabe61`, MIT. See `ATTRIBUTION.md`.
