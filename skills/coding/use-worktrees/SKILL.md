---
name: use-worktrees
description: Use when starting feature work that needs isolation from the current workspace, or before executing an implementation plan - ensures an isolated workspace exists via native tools or a git worktree fallback, asks which base ref to build from, keeps worktrees outside the repository by default, and never commits, merges, or edits the repo without explicit approval
---

# Use Worktrees

## Overview

Ensure work happens in an isolated workspace. Prefer your platform's native worktree tools. Fall back to manual git worktrees only when no native tool is available.

**Core principle:** Detect existing isolation first. Then use native tools. Then fall back to git. Never fight the harness. Never mutate the user's repository without consent.

**Consent rules — apply at every step:**

- Never `commit`, `merge`, `rebase`, `reset`, or fast-forward unless the user explicitly approved it.
- Never modify `.gitignore` and commit it automatically. If an ignore entry is needed, ask first.
- Never copy unpushed local commits or working-tree state into a new worktree unless the user tells you to.
- Do not create a worktree in the repository checkout when the user has not agreed to it.

**Announce at start:** "I'm using the use-worktrees skill to set up an isolated workspace."

## Step 0: Detect Existing Isolation

**Before creating anything, check if you are already in an isolated workspace.**

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
START_HEAD=$(git rev-parse --verify HEAD 2>/dev/null || echo unborn)
printf 'GIT_DIR=%s\nGIT_COMMON=%s\nBRANCH=%s\nSTART_HEAD=%s\n' "$GIT_DIR" "$GIT_COMMON" "$BRANCH" "$START_HEAD"
```

Keep the printed `START_HEAD` (`<START_HEAD>`) visible — you compare against it after a native tool creates a new worktree in Step 1a.

**Submodule guard:** Before concluding "already in a worktree," verify you are not in a submodule:

```bash
# If this returns a path, you're in a submodule, not a worktree — treat as normal repo
git rev-parse --show-superproject-working-tree 2>/dev/null
```

**If `GIT_DIR != GIT_COMMON` (and not a submodule):** You are already in a linked worktree. Skip to Step 2 (Project Setup). Do NOT create another worktree.

Report with branch state:

- On a branch: "Already in isolated workspace at `<path>` on branch `<name>`."
- Detached HEAD: "Already in isolated workspace at `<path>` (detached HEAD, externally managed). Branch creation needed at finish time."

**If `GIT_DIR == GIT_COMMON` (or in a submodule):** You are in a normal repo checkout.

Has the user already indicated their worktree preference in your instructions? If not, ask for consent before creating a worktree:

> "Would you like me to set up an isolated worktree? It protects your current branch from changes."

Honor any existing declared preference without asking. If the user declines consent, work in place and skip to Step 2.

## Step 1: Create Isolated Workspace

**You have two mechanisms. Try them in this order.**

### 1a. Native Worktree Tools (preferred)

The user has asked for an isolated workspace (Step 0 consent). Do you already have a way to create a worktree? It might be a tool with a name like `EnterWorktree` or `create_worktree`, a `/worktree` command, or a `--worktree` flag. If you do, use it, then continue below.

Native tools handle directory placement, branch creation, and cleanup automatically. Using `git worktree add` when you have a native tool creates phantom state your harness can't see or manage.

**Choose the base ref before creating.** Ask the user which branch or ref to build from. Suggest the repository's remote default branch as the default answer:

```bash
# Remote default branch, e.g. origin/trunk; fall back to origin/trunk if unset
git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/trunk
```

The user's answer always wins. Never silently start from the current checkout's HEAD or from `origin/HEAD` without saying so. Do not copy unpushed local commits or working-tree state into the new worktree unless the user explicitly asks.

**Work in the new worktree.** Some tools move your session into it (`EnterWorktree` does); others (`create_worktree`) leave you in your current checkout and return the new path. **Move into the new worktree path** — see "Move into the worktree" below — then run Step 2, Step 3, and all of the work there, not in the checkout you started from.

**Verify the base after creation.** Skip this if `<START_HEAD>` is `unborn`. Compare the new worktree's HEAD with the ref the user chose:

```bash
if [ "$(git rev-parse HEAD)" != "$(git rev-parse "<BASE_REF>")" ]; then
    echo "BASE MISMATCH: worktree=$(git rev-parse --short HEAD) requested=<BASE_REF>"
fi
```

If it prints `BASE MISMATCH:`, report both SHAs and ask your human partner which commit to build on. **Do not** run `git merge`, `git merge --ff-only`, `git reset`, or `git rebase` to reconcile it on your own — moving the branch is the user's call.

Only proceed to Step 1b if you have no native worktree tool available.

### 1b. Git Worktree Fallback

**Only use this if Step 1a does not apply** — you have no native worktree tool available. Create a worktree manually using git.

#### Directory Selection

Follow this priority order. Explicit user preference always beats the default.

1. **Check your instructions for a declared worktree directory preference.** If the user or a project instruction file has specified one (for example `~/.herdr/worktrees/<repo>/<slug>`), use it without asking.

2. **Otherwise default to an external directory, outside the repository:**

   ```bash
   slug="$(echo "<BRANCH_NAME>" | tr '/' '-')"
   repo="$(basename "$(git rev-parse --show-toplevel)")"
   worktree_path="$HOME/.worktrees/$slug/$repo"
   ```

   Worktrees live outside the repository, so no `.gitignore` change is ever needed. Grouping by `<slug>` first means one workspace can hold worktrees of several repositories side by side — for example `~/.worktrees/feat-auth/api` and `~/.worktrees/feat-auth/web` for the same feature across two repos.

3. **Project-local `.worktrees/` or `worktrees/`** at the project root — use **only when the user explicitly asks for a project-local directory**. If both exist, `.worktrees` wins.

#### Safety Verification (project-local directories only)

Skip this check when the selected directory is outside the repository (the default external path above, or an external path declared in your instructions — `git check-ignore` exits 128 outside the repository).

**Verify a project-local directory is ignored before creating the worktree** (substitute the project-local directory selected above, e.g. `.worktrees`):

```bash
git check-ignore -q "<project-local-worktree-dir>/"
```

**If NOT ignored (exit 1): STOP and ask the user.** Explain that an unignored worktree directory would commit the whole tree into the repository, and ask whether to add the entry to `.gitignore`, pick another directory, or cancel.

**Never** edit `.gitignore` and commit it on your own. If the user approves the entry, add it, leave the change in the working tree, and let the user commit it — or commit it only if the user explicitly asks.

#### Create the Worktree

```bash
# <BASE_REF> is the ref chosen with the user (Step 1a); user input wins.
# Default when nothing was said: the remote default branch (origin/trunk fallback).
git worktree add "$worktree_path" -b "$BRANCH_NAME" "<BASE_REF>"
```

**Sandbox fallback:** If `git worktree add` fails with a permission error (sandbox denial), tell the user the sandbox blocked worktree creation and you're working in the current directory instead. Then run setup and baseline tests in place.

### Move into the worktree

After the worktree exists, relocate the working directory so every later command, setup step, test, and edit happens in the worktree — not in the original checkout:

- **Native move (preferred):** if your harness has a tool to move the session or working directory (for example a session/workdir move command), use it so the whole session relocates. Report the new path.
- **Fallback:** otherwise `cd` into the worktree for all subsequent commands.

Do not leave the session pointed at the original checkout. Agents, editors, and terminals should all act on the worktree.

## Step 2: Project Setup

Detect the tooling the project **already uses** and use exactly that. Never substitute a different package manager or runner than the one the project has — a mismatched install rewrites the lockfile and breaks the build.

**Detect from the lockfile / manifest, then confirm with the user before installing:**

| Ecosystem | Signal | Command |
|---|---|---|
| Node.js | `pnpm-lock.yaml` | `pnpm install` |
| Node.js | `yarn.lock` | `yarn install` |
| Node.js | `bun.lockb` or `bun.lock` | `bun install` |
| Node.js | `deno.json` or `deno.jsonc` | `deno install` |
| Node.js | `package-lock.json` | `npm ci` (fallback `npm install`) |
| Python | `uv.lock` | `uv sync` |
| Python | `poetry.lock` or `[tool.poetry]` in `pyproject.toml` | `poetry install` |
| Python | `Pipfile` or `Pipfile.lock` | `pipenv install` |
| Python | `pdm.lock` or `[tool.pdm]` in `pyproject.toml` | `pdm install` |
| Python | `requirements.txt` | `pip install -r requirements.txt` |
| Rust | `Cargo.toml` | `cargo build` |
| Go | `go.mod` | `go mod download` |

**Confirm, don't guess.** State which manager you detected and from which file, then confirm with the user before running the install — always when:

- Several signals are present (for example both `package-lock.json` and `yarn.lock`),
- The manifest exists but no lockfile pins the manager (`package.json` with no lockfile, `pyproject.toml` with no manager section), or
- Nothing in the table matches.

When the signal is ambiguous or missing, **ask the user** which tool the project uses. Never fall back to a different manager than the project already uses. Run the command only for the ecosystem(s) the project actually has; skip the rest.

## Step 3: Verify Clean Baseline

Run the project's **own** test command — using the same manager detected in Step 2 — inside the worktree:

```bash
# Use the manager the project uses, e.g.
pnpm test / yarn test / bun test / npm test / cargo test / uv run pytest / poetry run pytest / go test ./...
```

If the project defines no test command, say so instead of inventing one.

**If tests fail:** Report failures, ask whether to proceed or investigate.

**If tests pass:** Report ready.

### Report

```
Worktree ready at <full-path>
Base <BASE_REF> (<short-sha>)
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

## Quick Reference

| Situation | Action |
|-----------|--------|
| Already in linked worktree | Skip creation (Step 0) |
| In a submodule | Treat as normal repo (Step 0 guard) |
| Native worktree tool available | Use it (Step 1a) |
| No native tool | Git worktree fallback (Step 1b) |
| Need a base ref | Ask the user; suggest remote default branch (`origin/trunk` fallback) |
| Instructions declare a worktree dir | Use it as-is |
| No declared dir | Default external `~/.worktrees/<slug>/<repo>` |
| User explicitly wants project-local | Use `.worktrees/` (or `worktrees/`) |
| Project-local dir not ignored | STOP and ask; never auto-edit or commit `.gitignore` |
| Worktree HEAD != chosen base | Report `BASE MISMATCH`, ask; never merge/ff/reset unprompted |
| After creation | Move the session/workdir into the worktree |
| Permission error on create | Sandbox fallback, work in place |
| Tests fail during baseline | Report failures + ask |
| No package.json/Cargo.toml | Skip dependency install |
| Ambiguous package manager | Ask the user; never substitute a manager the project does not use |
| Plan touches multiple repos | Create a matching worktree in each repo, same branch name, under the same `<slug>` workspace |

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "I'm obviously not in a worktree — no need to check" | Run Step 0. Harness-created isolation and submodules both fool eyeballing; the detection commands settle it. |
| "`git worktree add` is quicker than hunting for a native tool" | A native tool (e.g. `EnterWorktree`) owns placement, branching, and cleanup. Bypassing it is the #1 mistake — it creates phantom state your harness can't see or manage. |
| "I'll just start the worktree from the current HEAD" | Ask the user for the base ref. Starting from the wrong base drags in commits the user did not choose, or drops the ones they did. |
| "I'll fast-forward the branch to match the base — it's harmless" | Moving a branch is the user's decision. Report the mismatch and ask; never `merge`, `--ff-only`, `reset`, or `rebase` on your own. |
| "The worktree dir is surely ignored already" | A project-local worktree dir that is not ignored commits the whole tree into the repo. Check, and if it is not ignored, stop and ask. |
| "Adding the ignore entry and committing is faster" | That is an unprompted commit to the user's repository. Ask first; never commit it yourself. |
| "I'll stay in the original checkout, it's close enough" | Later commands would mutate the wrong tree. Move the session/workdir into the worktree. |
| "The workspace is fresh — baseline tests can wait" | A dirty baseline makes every later failure ambiguous. Run the tests now; proceeding past failures is your human partner's call. |
| "`npm install` (or `pip install`) is close enough for any project" | A manager the project does not use rewrites the lockfile and breaks the build. Detect the project's manager from its lockfile and confirm it before installing. |
