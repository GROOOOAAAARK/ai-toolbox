# Atomic Commits

Skill for enforcing one-concern-per-commit when the user requests atomic commits.

## When to Use

- User asks to commit with atomic commits
- Splitting mixed changes (feature + docs + refactor) before commit
- Atomic commits with emoji messages (pairs with `commit-emoji-message`)
- Atomic commits with conventional messages (pairs with `commit-conventional`)

## Scope

Agent-only workflow: analyze, split, stage, and commit sequentially. Message formatting is delegated to the appropriate commit-message skill.
