# Gates

Nothing advances without passing its gate. Gates are binary: pass or fail, no "looks fine".

| Gate | Owner | Blocks |
|---|---|---|
| G0 Plan | human | all dispatch |
| G0s Spec | spec-review + human | dependent impl nodes |
| G1 Node | verify + tri-review | the node's commit |
| G2 Loop | human | after 3 failed attempts |
| G2s Spec drift | human | resumption of the node |
| G3 Commit | atomic-commits | the next node's log entry |
| G4 Done | criteria trace + tri-review | closing the graph |

## G0 Plan
Human approves the graph: acceptance criteria, nodes, deps, gates. No work before this.

## G0s Spec
Spec reviewer PASS, then human accepts the ADR. See `spec-node.md`.

## G1 Node
Every touched repo's verify command is green, and the one-pass tri-review returned PASS. Evidence recorded in the ledger.

## G2 Loop
Max 3 attempts per node. On the third failure, stop and ask the human: retry (fresh subagent), replan, or abort.

## G2s Spec drift
Spec revision returns to the spec node and needs human re-acceptance before resuming.

## G3 Commit
Only after G1. Run `coding-atomic-commits`, one commit set per repo. Record the resulting shas in the ledger.

## G4 Done
Every acceptance criterion is traced to evidence, and a final one-pass tri-review over the combined diff passes.
