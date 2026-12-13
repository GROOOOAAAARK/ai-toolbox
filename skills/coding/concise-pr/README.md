# Concise PR

Skill for writing short, reviewer-friendly PR/MR descriptions and opening the PR.

It detects the issue key from the conversation, uses the repo's PR template when one exists (GitHub, GitLab, Bitbucket, Azure DevOps, Gitea), and otherwise falls back to `Motivation` / `Solution` / `How has it been tested?`. Checkboxes are ticked only for tests that actually ran, and the PR is created with a repo-style title and the current user assigned.

## When to Use

- Opening a PR/MR once the work is committed
- Writing or refreshing a PR/MR description
- Updating an existing PR body after more commits land

## Requirements

- `gh` (GitHub) or `glab` (GitLab) installed and authenticated
