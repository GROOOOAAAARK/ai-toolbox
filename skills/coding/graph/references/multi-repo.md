# Multi-repo workspaces

A workspace may hold several git repos side by side, each possibly a worktree.

## Rules

- Never assume one git root. Every git command: `git -C <repo> ...`.
- Always qualify paths: `api:src/auth.rs`.
- **One implementation agent per repo.** A node touching N repos runs N agents, each scoped to one repo.
- Each agent commits only its own repo, and only after G1.
- Verify runs per repo in its cwd. The node passes only when all touched repos are green.
- Parallel nodes may span different repos. Same repo → serialize, unless a worktree-per-node is explicitly requested.

## Worktrees

- Multi-repo workspace → worktree per repo by default, under `.worktrees/<slug>/<repo>/`.
- Single repo and ownership unclear → ask before creating one.

## Baselines

- Record each repo's sha at G0 in the ledger.
- Repos must start clean. List pre-existing dirty files; reviewers ignore them.

## Commits

- Only after G1, via `coding-atomic-commits`, per repo.
- Message: `<slug>: <node id> <intent>`.

## Cross-repo contract changes

- Model as a `spec` node: define the interface, add both-side stubs.
- Then a producer node, then a consumer node.
- Join verify runs both sides' tests.
