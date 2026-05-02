---
name: coding-commit-emoji-message
description: Use this skill whenever the user asks to create, write, suggest, or prepare commit messages with emojis. It analyzes changes, keeps commits atomic, uses the zig-commit-emoji CLI search/list commands, selects the most specific returned emoji, and writes a descriptive commit message.
---

# Commit Emoji Message

## Goal

Create descriptive and useful commit messages from repository changes, prefixed with the most adapted emoji returned by the `zig-commit-emoji` CLI.

## Workflow

1. Inspect changes:
   - Run `git status --short`.
   - Prefer `git diff --cached` for staged changes.
   - Use `git diff` if nothing is staged or the user asks about unstaged changes.
   - Include untracked files only when they belong to the same atomic change.

2. Keep commits atomic:
   - Do not group unrelated changes in one commit.
   - Commit one file or a small cohesive set of files at a time when the work contains multiple concerns.
   - Split by intent: feature, fix, docs, tests, refactor, config, dependencies, CI, release, cleanup, or deletion.
   - If staged changes contain multiple concerns, tell the user the proposed commit split instead of writing one broad message.

3. Infer the primary intent of the atomic change:
   - Feature: new user-visible behavior or capability.
   - Fix: bug, regression, incorrect behavior.
   - Docs: documentation-only change.
   - Tests: test additions or updates.
   - Refactor/style: structure, formatting, cleanup, no behavior change.
   - Performance, security, CI, dependencies, config, release, or deletion when clearly dominant.

4. Pick a short CLI search keyword from that intent:
   - `feature` for new features.
   - `fix` or `bug` for bug fixes.
   - `documentation` for docs.
   - `test` for tests.
   - `format` or `structure` for style/refactor.
   - `performance`, `security`, `dependencies`, `config`, `ci`, `release`, or `remove` when appropriate.

5. Search the CLI:

```bash
zig-commit-emoji search -k "<keyword>"
```

If the binary is not installed but this is the `zig-commit-emoji` repository, build/run the local CLI:

```bash
zig build
./zig-out/bin/zig-commit-emoji search -k "<keyword>"
```

6. If search results do not contain a precise match, inspect the full list:

```bash
zig-commit-emoji list
```

For local repository fallback:

```bash
./zig-out/bin/zig-commit-emoji list
```

7. Choose the emoji only from CLI output:
   - Always use the most specific emoji available for the atomic change.
   - Prefer precise gitmoji meanings over broad conventional-commit categories.
   - Example: use dependency, config, CI, security, deletion, test, or docs emojis when those fit better than generic feature/fix emojis.
   - If several emojis fit, choose the one matching the highest-impact part of the atomic diff.
   - Do not invent an emoji that was not returned by `search` or `list`.

8. Write the commit message:
   - Format: `<emoji> <descriptive message>`
   - Use imperative mood: `Add`, `Fix`, `Update`, `Remove`, `Refactor`.
   - Keep the subject concise, usually under 72 characters.
   - Mention the actual purpose, not file names alone.

## Output Format

Return:

```markdown
<emoji> <descriptive message>
```

If changes should be split, return:

```markdown
Proposed atomic commits:
- <emoji> <message for concern 1>
- <emoji> <message for concern 2>
```

If useful, include one short note naming the CLI result used:

```markdown
<emoji> <descriptive message>

Selected from: <emoji> - <CLI description>
```

## Examples

CLI result:

```text
✨ - Introduce new features.
```

Commit message:

```markdown
✨ Add search support for gitmoji descriptions
```

CLI result:

```text
🐛 - Fix a bug.
```

Commit message:

```markdown
🐛 Fix keyword matching for lowercase searches
```
