# Gates

Nothing advances without passing its gate. Gates are binary: pass or fail, no "looks fine".

| Gate | Owner | Blocks |
|---|---|---|
| G0 Plan | human | all dispatch |
| G0s Spec | spec reviewer + human | dependent impl nodes |
| G1 Node | verify + one-pass tri-review | the node's G3 commit |
| G2 Loop | human | after 3 failed attempts |
| G2s Spec drift | human | resumption of the node |
| G3 Commit | coding-atomic-commits | the next node's dispatch |
| G4 Done | criteria trace + final review | closing the graph |

## G0 Plan
Human approves the graph: acceptance criteria, nodes, deps, gates. No work before this.

## G0s Spec
The spec reviewer passes the ADR on decision quality, then a human accepts it. Only then may dependent impl nodes dispatch. See `spec-node.md`.

## G1 Node
Every touched repo's verify command is green, and the one-pass tri-review (spec, security, quality) over the union diff of all repos returned PASS. One pass, not one per repo. Security may be skipped only when the node touches no sensitive surface. Evidence recorded in the ledgers.

## G2 Loop
Max 3 attempts per node. On the third failure, stop and ask the human: retry (fresh subagent), replan, or abort.

## G2s Spec drift
A spec revision returns to the spec node and needs human re-acceptance before resuming. Dependent nodes' prior results are invalidated.

## G3 Commit
Only after G1. Run `coding-atomic-commits`, one commit set per repo, each commit a single concern. Record the resulting shas in the ledgers.

## G4 Done
Every acceptance criterion is traced to evidence, and a final review over the combined diff passes.
