---
name: coding-atomic-commits
description: Enforces atomic commits when the user asks to commit with atomic commits, whether using emoji or conventional commit messages. Splits mixed changes by intent, stages and commits one concern at a time, and delegates message formatting to commit-emoji-message or commit-conventional. Use when the user mentions atomic commits, one commit per change, or splitting commits before commit, stage, or push.
---

# Atomic Commits

## Goal

Keep every commit focused on a single concern. When the user asks for atomic commits, analyze the diff, split unrelated work, and commit sequentially — never silently batch mixed intents into one commit.

This skill owns **splitting and staging**. It does not own commit message format.

## When to Use

Apply when the user asks to commit with atomic commits, including:

- Atomic commits with emojis
- Atomic commits with conventional commits
- Splitting work into multiple commits before staging or pushing

Do not apply to generic commit requests that omit atomic intent.

## Atomic Definition

One commit = **one intent**. Multiple files are fine when they serve the same intent.

Split by intent when concerns differ:

- feature, fix, docs, tests, refactor, config, dependencies, CI, release, cleanup, deletion

### Architecture-Aware Splits

When the project uses layered or modular layout (clean architecture, hexagonal, DDD, ports/adapters), split by layer or folder **only when each slice is independently reviewable and buildable**.

Signals: `domain/`, `core/`, `application/`, `infrastructure/`, `presentation/`, `adapters/`, `ports/`.

Keep coupled changes together. Example: a domain type and its adapter that only exists for that type belong in one commit. A domain model and unrelated infra wiring belong in separate commits.

Do not split blindly by file count or folder name alone.

## Message Format Delegation

After each atomic slice is staged, delegate message writing:

| User format | Delegate to |
|---|---|
| Emoji / gitmoji | [`commit-emoji-message`](../commit-emoji-message/SKILL.md) |
| Conventional | [`commit-conventional`](../commit-conventional/SKILL.md) |

Never duplicate emoji CLI or conventional-commit formatting rules here.

## Workflow

1. **Inspect changes**
   - Run `git status --short`
   - Run `git diff --cached` for staged changes; use `git diff` when nothing is staged
   - Include untracked files only when they belong to the current atomic slice

2. **Classify intents**
   - Group files and hunks by intent
   - Apply architecture-aware rules when layers are independent
   - If one group remains, proceed to a single commit

3. **Split mixed work**
   - When multiple intents are present, list proposed atomic commits before executing
   - Format:

   ```markdown
   Proposed atomic commits:
   1. <intent summary> — <files or areas>
   2. <intent summary> — <files or areas>
   ```

   - Ask the user only when the split is ambiguous. If the user already requested atomic commits, proceed without an extra confirmation step.

4. **Commit sequentially**
   - Unstage everything: `git reset HEAD` (when needed)
   - For each atomic slice:
     1. Stage only that slice (`git add` specific paths or patches)
     2. Delegate message formatting to the appropriate skill
     3. Commit with the delegated message
     4. Verify with `git status --short` before the next slice
   - Never leave unrelated changes staged while committing one slice

5. **Verify**
   - After all commits, working tree should reflect only intentional uncommitted work
   - Run `git log --oneline -n <count>` to confirm one concern per commit

## Rules

- Do not group unrelated changes in one commit
- Do not commit when staged changes still mix intents
- Do not invent commit messages here — delegate to the format skill
- Do not amend, force-push, or rewrite history unless the user explicitly asks
- Do not skip hooks

## Examples

**Mixed feature and docs**

```markdown
Proposed atomic commits:
1. feat — add JWT validation middleware — src/auth/middleware.ts, src/auth/types.ts
2. docs — document auth flow — README.md
```

Execute: commit 1, then commit 2.

**Layered project, independent slices**

```markdown
Proposed atomic commits:
1. feat — add Order aggregate — domain/order.ts, domain/order.test.ts
2. feat — add Order repository adapter — infrastructure/order_repo.ts
```

Execute only when the domain slice stands alone without the adapter.

**Single intent, multiple files**

One commit covering `src/search/index.ts`, `src/search/filter.ts`, and `tests/search.test.ts` when all implement the same search feature.
