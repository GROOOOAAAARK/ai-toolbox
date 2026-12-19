# Multi-repo workspaces

A workspace may hold several git repos side by side, each possibly a worktree.

## Rules

- Never assume one git root. Every git command: `git -C <repo> ...`.
- Always qualify paths: `api:src/auth.rs`.
- **One implementation agent per repo.** A node touching N repos runs N agents, each scoped to one repo.
- Run verify per repo in its cwd. The node passes only when all touched repos are green.
- Run the one-pass tri-review over the **union** diff of all touched repos — build one review package per repo (`graph-review-package -C <repo> --worktree PLAN`), concatenate, review once.
- Commit per repo at G3, via `coding-atomic-commits`, one commit set per repo.
- Parallel nodes may span different repos. Same repo → serialize, unless a worktree-per-node is explicitly requested.

## Workspace root

Artifacts live at `<GRAPH_ROOT>/.agent/graphs/<slug>/`, outside any repo, so one ledger covers every repo. Set `GRAPH_ROOT` to the session directory; without it, `graph-workspace` falls back to the repo toplevel (single-repo use).

## Worktrees

- Multi-repo → one worktree per repo, same branch name, via `coding-use-worktrees`.
- Single repo and ownership unclear → ask before creating one.

## Baselines

- Record each repo's sha at G0 in `GRAPH.md`.
- Repos start clean. List pre-existing dirty files; reviewers ignore them.

## Commits

- Only after G1, via `coding-atomic-commits`, per repo.
- Ledger line: `Task <N>: complete (commits <base7>..<head7> per repo, review clean)`.

## Cross-repo contract changes

- Model as a `spec` node: define the interface, add both-side stubs.
- Then a producer node, then a consumer node.
- The join node's verify runs both sides' tests.
