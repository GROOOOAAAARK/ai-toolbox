# Graph: <task>

- Plan: <docs/plans/YYYY-MM-DD-feature.md>
- GRAPH_ROOT: <session dir>

## Acceptance
1. <testable criterion>
2. <testable criterion>

## Nodes
| id | type | intent | deps | repos | verify | status | att | exec |
|----|------|--------|------|-------|--------|--------|-----|------|
| n1 | impl | <one line> | — | api | `zig build test` | pending | 0 | agent |
| n2 | spec | <decision> | — | api,web | adr accepted | pending | 0 | agent |

Status: `pending` → `active` → `blocked` → `done`. No other states.

## Baselines
| repo | sha at G0 |
|------|-----------|
| api | <sha> |

## Gate log
| gate | node | verdict | evidence |
|------|------|---------|----------|
| G0 | — | approved | human, <date> |

## Next
<node id>: <next action>
