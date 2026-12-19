# Use Worktrees

Skill for setting up an isolated git worktree before feature work, so changes never land on the wrong branch.

It detects whether you are already in a linked worktree, prefers your platform's native worktree tool and falls back to `git worktree`, asks which base ref to build from, keeps worktrees **outside** the repository by default (`~/.worktrees/<slug>/<repo>`), detects the project's own package manager before running setup, and moves the working directory into the worktree so agents and terminals act on the isolated tree.

Grouping by `<slug>` first means one workspace can hold worktrees of several repositories side by side — for example `~/.worktrees/feat-auth/api` and `~/.worktrees/feat-auth/web` for the same feature across two repos.

## When to Use

- Starting feature work that needs isolation from the current workspace
- Before executing an implementation plan
- Any time you want the work on its own branch without touching the main checkout

## Requirements

- `git`
- Optional: a native worktree tool (used when available), and a harness that can move the session/working directory

## Origin

Adapted from the **`using-git-worktrees`** skill in [`obra/superpowers`](https://github.com/obra/superpowers), pinned at commit [`522986dabe61efd8bee711a6ffe30df679cf6195`](https://github.com/obra/superpowers/commit/522986dabe61efd8bee711a6ffe30df679cf6195) (path `skills/using-git-worktrees/SKILL.md`).

## What was fixed

The upstream skill was a legitimate isolation guide, but several of its instructions had the agent mutate the user's repository without consent, guess the project's tooling, and leave the session in the original checkout. This version changes that:

| # | Upstream behavior | Fixed behavior |
|---|---|---|
| 1 | Defaulted to a project-local `.worktrees/`, and when the directory was not gitignored it **added the entry and committed it automatically** | Defaults to an **external** directory (`~/.worktrees/<slug>/<repo>`), so no ignore entry is needed. Project-local is used only when the user asks, and an unignored directory now **stops and asks** — never an auto-edit or auto-commit |
| 2 | After a native tool created the worktree, it **auto-ran `git merge --ff-only <START_HEAD>`** to reconcile the base | **Asks the user which base ref to build from** (suggesting the remote default branch, `origin/trunk` fallback), and on any mismatch reports `BASE MISMATCH` and stops. It never merges, fast-forwards, resets, or rebases unprompted |
| 3 | Left the session in the original checkout | **Moves the session/working directory into the worktree** (native move when available, otherwise `cd`), so agents, editors, and terminals act on the isolated tree |
| 4 | No explicit guard against unrequested repository changes | Adds **consent rules**: no `commit` / `merge` / `rebase` / `reset` / fast-forward without explicit approval, and no copying of unpushed local state into a new worktree unless the user asks |
| 5 | Project setup blindly ran `npm install` / `pip install` / `poetry install` regardless of the project's actual tooling | **Detects the project's own package manager** from its lockfile (`pnpm` / `yarn` / `bun` / `deno` / `npm`, `uv` / `poetry` / `pipenv` / `pdm` / `pip`), **confirms it with the user**, and never substitutes a manager the project does not use. The baseline test command uses the same manager |

Everything else — Step 0 isolation detection, the submodule guard, and native-tool preference — is kept from upstream.

## Quick start

```bash
# 1. Detect isolation (already in a worktree? stop here)
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)

# 2. Create from the ref the user chose (external path, no .gitignore change)
#    <slug>/<repo> lets one workspace hold worktrees of several repos
git worktree add "$HOME/.worktrees/<slug>/$(basename "$(git rev-parse --show-toplevel)")" -b "<branch>" "<base-ref>"

# 3. Move into it, then set up and run baseline tests there
cd "$HOME/.worktrees/<slug>/$(basename "$(git rev-parse --show-toplevel)")"
```
