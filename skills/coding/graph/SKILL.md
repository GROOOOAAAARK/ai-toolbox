---
name: coding-graph
description: Run coding work as a graph of nodes with gates. Structures multi-step, multi-repo, multi-agent delivery — a ledger under .agent/graphs/, optional spec nodes that write ADRs under docs/adrs/, implementation subagents (one per repo, never committing), a single one-pass tri-review (spec, security, quality) over all repos, then commits via coding-atomic-commits. Use when work spans multiple steps, repos, or sessions, needs subagents, needs human checkpoints, or needs a decision recorded before implementation.
---

# Coding Graph

Run coding work as a graph of nodes with gates. You are the runtime: this session schedules nodes, stores state in a ledger, dispatches subagents, and enforces gates. No framework, no runner.

## When to use

- Work spans multiple steps, repos, or sessions
- Implementation needs subagents and/or human checkpoints
- A decision must be recorded (ADR) before implementation

Small task, one repo, one session: skip the ledger, work in chat.

## Vocabulary

- **Graph** — the task as nodes plus dependencies, recorded in a ledger.
- **Node** — one unit of work with a single intent.
- **Gate** — a stop point. Nothing advances without passing it.
- **Loop** — a bounded edge back: retry, or spec revision.
- **Ledger** — `GRAPH.md`: statuses, verdicts, evidence links.
- **Brief** — what you hand a subagent. **Verdict** — what it returns.

## Artifacts

```
<workspace>/
  docs/adrs/                      # spec node output
  .agent/graphs/<slug>/           # ledger (gitignored)
    GRAPH.md
    nodes/<id>/{brief,result,review-spec,review-security,review-quality}.md
  .worktrees/<slug>/<repo>/       # default for multi-repo
```

Create the ledger lazily: on the first subagent or the first human gate. Start from `templates/GRAPH.md`. Gitignore `.agent/` at the workspace root.

## Node types

- `impl` — default. Produce code.
- `spec` — optional. Feasibility, options evaluation, ADR. See `references/spec-node.md`.

## Node cycle

1. **Entry** — deps done; for dependents of a spec node, its ADR is human-accepted.
2. **Dispatch** — one implementation subagent per touched repo (`references/multi-repo.md`). Write each `brief.md` from `templates/brief.md` first. Subagents never commit.
3. **Verify** — run the verify commands yourself, in each repo's cwd. All touched repos must be green.
4. **Spec drift?** — if impl or verify proves the spec wrong, stop. Return to the spec node, human re-accepts the ADR, re-brief dependents. Log `spec-revision`.
5. **Tri-review** — one pass over the union diff of all touched repos. See "One-pass review".
6. **Fix** — any FAIL: findings back to the implementation subagent, attempt++. Attempt 3 → G2.
7. **Commit** — only after G1 passes, use the `coding-atomic-commits` skill, one commit set per repo.
8. **Log & next** — update the ledger, pick the next ready node (deps done, status pending).

Update the ledger before every gate; reread it at every node start.

## Gates

| Gate | When | Pass |
|---|---|---|
| G0 Plan | before any dispatch | human approves the graph |
| G0s Spec | spec node done | spec-review PASS + human accepts ADR |
| G1 Node | verify green, all repos | tri-review one pass, all repos, PASS |
| G2 Loop | attempt 3 fails | human: retry / replan / abort |
| G2s Spec drift | spec wrong mid-impl | return to spec node, human re-accepts |
| G3 Commit | after G1 | atomic-commits, one commit set per repo |
| G4 Done | all nodes done | criteria traced to evidence + final tri-review |

Detail: `references/gates.md`.

## One-pass review

Run the spec, security, and quality reviewers **once per node**, in parallel, over the union diff of every touched repo (`git -C <repo> diff` for each). Never 3 reviewers per repo. The node passes only when all 3 return PASS and every repo's verify is green. The security reviewer may be skipped when the node touches no sensitive surface.

## Multi-agent choice

| Node weight | Exec |
|---|---|
| trivial, one file | main agent directly |
| normal | one implementation subagent per repo |
| several ready, disjoint scopes | run in parallel, cap 3 |

Record `exec` per node in the ledger. On attempt 3, dispatch a fresh subagent with the prior findings — not the same context.

## Sub-skills

| Skill | Role |
|---|---|
| `coding-graph-implement` | Implementation subagent role |
| `coding-graph-review-spec` | Diff vs intent/criterion; ADR decision quality |
| `coding-graph-review-security` | Trust boundaries, validation, secrets, authz |
| `coding-graph-review-quality` | Strict maintainability lens |

## Contracts

Brief: `templates/brief.md`. Verdict: `templates/verdict.md`. Multi-repo: `references/multi-repo.md`.
