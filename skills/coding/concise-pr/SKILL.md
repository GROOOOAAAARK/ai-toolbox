---
name: concise-pr
description: Writes a concise pull request / merge request description and opens the PR. Detects the issue key from the conversation, uses the repo's PR template when one exists and otherwise a short Motivation / Solution / How has it been tested structure, ticks only tests that actually ran, then creates the PR with a repo-style title. Use when opening a pull request or merge request, or when writing or updating a PR description.
---

# Concise PR

## Goal

Write a description a reviewer can read in 30 seconds, then open the PR.

This skill owns **description + title + creation**. It does not own:

- commit messages → `coding-commit-conventional` or `coding-commit-emoji-message`
- commit splitting → `coding-atomic-commits`
- review guides for someone else's PR → `coding-review-guide`

## When to Use

- Opening a PR/MR once the work is committed
- Writing or refreshing a PR/MR description
- Updating an existing PR body after more commits land

## Do Not Use

- Writing commit messages
- Producing a review guide (`coding-review-guide`)
- Long-form design docs, changelogs, or release notes

## Prerequisites

- `gh` (GitHub) or `glab` (GitLab) installed and authenticated
- The work is committed and the branch is ready to publish

## Workflow

### 1. Gather facts

```bash
git rev-parse --abbrev-ref HEAD
git log --oneline <base>..HEAD
git diff --stat <base>...HEAD
git remote get-url origin
```

- **Platform**: ask the CLIs, do not grep the remote URL (SSH host aliases like `git@github-work:owner/repo.git` hide the host): `gh repo view --json nameWithOwner` succeeds → GitHub, `gh`; `glab repo view` succeeds → GitLab, `glab`
- **Base branch**: `git config branch.<branch>.merge` when set, else the remote default (`gh repo view --json defaultBranchRef`, `glab repo view`)
- **Issue key**: scan the user's messages for `#`-prefixed keys (`#123`, `#PROJ-123`, `#ENG-456`). Found → first line of the body. Not found → omit the line. Never invent a key and never block on one.

### 2. Pick the body source

**A repo template wins.** Check case-insensitively, in this order:

| Platform | Paths |
|---|---|
| GitHub | `.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `.github/PULL_REQUEST_TEMPLATE/*.md`, `docs/pull_request_template.md`, `PULL_REQUEST_TEMPLATE.md` |
| GitLab | `.gitlab/merge_request_templates/*.md` |
| Bitbucket | `.bitbucket/pull_request_template.md` |
| Azure DevOps | `.azuredevops/pull_request_template.md`, `.vsts/pull_request_template.md`, `.azuredevops/pull_request_template/*.md`, `.../pull_request_template/branches/<base>.md` |
| Gitea / Forgejo | `.gitea/pull_request_template.md`, `.gitea/PULL_REQUEST_TEMPLATE.md`, `.forgejo/pull_request_template.md` |

Several templates → prefer the one matching the change (bug / feature / hotfix, or the branch name). Ask only when genuinely ambiguous.

**No template → use this skeleton:**

```markdown
#KEY

## Motivation

<1-2 sentences: why this change is needed>

## Solution

<1-2 sentences: what it does and how>

## How has it been tested?

- [x] Unit — `pnpm test:unit`
- [ ] Integration — `pnpm test:int`
- [ ] Manual e2e
```

The `#KEY` line appears only when a key was found, followed by a blank line.

### 3. Fill it

- Keep template headings, order, and checkbox lists verbatim
- Delete HTML comment hints (`<!-- ... -->`) and placeholder text
- Every section: 2 sentences maximum. Section that does not apply → `N/A`
- Template with no testing section → append the fallback `## How has it been tested?` at the end

### 4. Testing checkboxes

Detect the layers that exist in the repo: test configs, CI workflows, package scripts (`test`, `test:unit`, `test:int`, `e2e`), and `test/`, `integration/`, `e2e/`, `cypress/`, `playwright/` directories. One checkbox per real layer, command in backticks. Nothing detectable → Unit / Integration / Manual e2e / Automated e2e.

Tick a box **only** when the agent ran that command in this session and it passed, or the user said it passed. Never tick on inference or "should work". If the standard test command is cheap, run it once before writing the body. Leave the rest unchecked — unchecked boxes are honest, not failures.

### 5. Title

Mirror the repo (`gh pr list --limit 20 --json title`, `glab mr list`):

- Recent titles carry issue keys → include the detected key
- Recent titles are conventional (`feat: …`) → use that form
- Otherwise: imperative summary, 72 characters max, no trailing period
- **First letter lowercase** — `add JWT rotation for Stripe webhooks`, not `Add JWT rotation …`. In the title, capitals only for acronyms, proper nouns, company or trademark names, and surnames

### 6. Create or update

Check whether a PR already exists for the branch (`gh pr view --json number,url`, `glab mr view`) — that decides create vs update.

Write the body to a temp file, never to a repo file:

```bash
body="$(mktemp)"
cat > "$body" <<'EOF'
...body...
EOF
```

Push only when the branch has no upstream, and never force:

```bash
git rev-parse --abbrev-ref --symbolic-full-name @{u} || git push -u origin HEAD
```

GitHub:

```bash
gh pr create --title "<title>" --body-file "$body" --base <base> --assignee @me
gh pr edit <number> --body-file "$body"
```

GitLab (`glab` has no `--description-file`):

```bash
glab mr create -t "<title>" -d "$(cat "$body")" --target-branch <base> --assignee <user>
glab mr update <number> -d "$(cat "$body")"
```

- Assign the current user by default (`--assignee @me`; on GitLab resolve the username with `glab api user`)
- No labels, reviewers, or draft unless the user asked
- No confirmation step: create the PR, delete the temp file, report the URL. Wait for approval first only when the user asked to review the description before it goes out

## Rules

Hard caps — if a section is over, rewrite it, do not trim:

- Motivation: 2 sentences maximum
- Solution: 2 sentences maximum
- Every template section: 2 sentences maximum
- Fallback body: 15 lines maximum

Never write:

- A capital first letter in the title: `add retry to webhook dispatch`, never `Add retry to webhook dispatch`
- Capitalised words in the title beyond acronyms (`API`, `JWT`), proper nouns, company or trademark names (`Stripe`, `PostgreSQL`, `GitHub`), and surnames (`McDonald`)
- "This PR …" openers, or a summary of the summary
- File-by-file narration or a restated diff
- Emoji, marketing adjectives ("robust", "seamless", "comprehensive")
- Bullet lists inside Motivation or Solution
- Harness / AI attribution footers unless the user asks for one

## Output Format

With an issue key:

```markdown
#PROJ-123

## Motivation

Webhook retries drop events when the receiver returns 5xx for more than 10s.

## Solution

Add exponential backoff with a dead-letter queue after 5 attempts.

## How has it been tested?

- [x] Unit — `go test ./internal/webhook/...`
- [ ] Integration — `go test -tags=integration ./...`
- [ ] Manual e2e
```

Without a key: the same, minus the first line.

Bad — never produce this:

```markdown
# Summary

This PR implements a comprehensive, robust solution for webhook retries.

## Changes
- internal/webhook/retry.go: added backoff
- internal/webhook/queue.go: added DLQ
- internal/webhook/retry_test.go: added tests

## Testing
All tests pass.
```

Why it fails: "This PR" opener, marketing adjectives, file-by-file narration, an untested claim, no checkboxes.
