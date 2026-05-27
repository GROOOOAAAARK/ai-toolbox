---
name: coding-commit-conventional
description: Writes Conventional Commits 1.0 messages when the user asks for conventional commits. Infers type, optional scope, and subject from staged or unstaged changes; adds body or footer only when needed. Use when the user mentions conventional commits, type(scope) format, or prefixes like feat:, fix:, or chore:.
---

# Commit Conventional

## Goal

Create descriptive commit messages following [Conventional Commits 1.0](https://www.conventionalcommits.org/) from repository changes.

This skill owns **message format only**. It does not split mixed changes — delegate splitting to [`atomic-commits`](../atomic-commits/SKILL.md) when the user also wants atomic commits.

## When to Use

Apply when the user asks to write or suggest conventional commit messages, including:

- Conventional commit for staged changes
- Conventional commits paired with atomic workflow (message only per slice)

Do not apply to generic commit requests that omit conventional intent.

## Allowed Types

Use the type that best matches the primary intent:

| Type | Use when |
|---|---|
| `feat` | New user-visible behavior or capability |
| `fix` | Bug, regression, or incorrect behavior |
| `docs` | Documentation-only change |
| `style` | Formatting, whitespace, semicolons — no logic change |
| `refactor` | Code structure change — no behavior change |
| `perf` | Performance improvement |
| `test` | Adding or updating tests |
| `build` | Build system or external dependencies |
| `ci` | CI configuration or scripts |
| `chore` | Maintenance that does not fit above |

Do not invent custom types unless the user explicitly requests them.

## Scope

Scope is optional.

- Infer from path or module when obvious: `src/auth/` → `auth`, `packages/ui/` → `ui`
- Omit scope when unclear — do not guess
- Use lowercase, no spaces

## Subject Rules

- Format: `<type[(scope)]>: <subject>`
- Imperative mood: `add`, `fix`, `remove`, `update` — not past tense
- No trailing period
- Keep under 72 characters when possible
- Describe purpose, not file names alone

## Body and Footer

**Default:** subject line only.

Add a body when:

- The change is non-obvious from the subject alone
- Migration steps, rationale, or trade-offs help reviewers
- The user asks for a detailed message

Body format: blank line after subject, then wrapped paragraphs.

Add a footer when:

- **Breaking change:** `type(scope)!: subject` in header, plus footer `BREAKING CHANGE: <description>`
- **Issue reference:** `Refs #123` or `Closes #123` when the user mentions an issue

Do not add body or footer by default.

## Workflow

1. **Inspect changes**
   - Run `git status --short`
   - Prefer `git diff --cached` for staged changes
   - Use `git diff` if nothing is staged or the user asks about unstaged changes

2. **Check atomicity**
   - If staged changes mix intents, tell the user to use [`atomic-commits`](../atomic-commits/SKILL.md) first
   - Do not write one broad message covering unrelated concerns

3. **Infer type and scope**
   - Map the diff to one allowed type
   - Add scope only when path or module is clear

4. **Write the message**
   - Compose subject first
   - Add body or footer only when rules above apply

## Output Format

Single commit:

```markdown
<type>(<scope>): <subject>
```

Scope omitted when not used:

```markdown
<type>: <subject>
```

With body:

```markdown
<type>(<scope>): <subject>

<body paragraph explaining why or how>
```

Breaking change:

```markdown
feat(api)!: remove legacy v1 endpoints

BREAKING CHANGE: v1 routes removed; clients must migrate to v2.
```

Multiple messages (when user lists atomic slices):

```markdown
Proposed conventional commits:
- feat(auth): add JWT validation middleware
- docs: document authentication flow
```

## Examples

```markdown
feat(search): add filter by category
```

```markdown
fix: prevent null crash on empty response
```

```markdown
refactor(domain): extract Order aggregate

Move validation logic out of service layer for clearer boundaries.
```

```markdown
ci: add lint step to pull request workflow
```
