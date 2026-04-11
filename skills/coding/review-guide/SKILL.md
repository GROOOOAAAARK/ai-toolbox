---
name: coding-review-guide
description: >
  Use this skill when asked for guidance on reviewing a pull request or merge request.
  Fetches PR/MR details and ticket context, analyses the changes against the codebase,
  and produces a structured markdown review guide with diagrams, a recommended file review
  order, and attention points.
---

# PR / MR Review Guide

## When to Activate

The user asks for help reviewing a pull request or merge request — e.g. "help me review this PR", "guide me through this MR", "PR review guidance", "review guide for #123".

## Prerequisites

- **GitHub PRs**: the `gh` CLI must be installed and authenticated.
- **GitLab MRs**: the `glab` CLI must be installed and authenticated.
- **Ticket context** (optional but recommended): the Blitzit MCP server configured (see `mcp/blitzit/`), or the user can paste a URL / text description instead.

---

## Step 1 — Gather Inputs

If the user has not already provided them, ask for:

1. **Change request identifier** — one of:
   - GitHub PR: `#123`, `owner/repo#123`, or a `github.com` pull request URL
   - GitLab MR: `!456`, `group/project!456`, or a `gitlab.com` merge request URL
2. **Ticket or spec reference** — one of:
   - A Blitzit task name or ID (will be fetched via the Blitzit MCP)
   - A URL to a ticket (Linear, Jira, or any web page)
   - Pasted text describing the requirements

Detect the platform from the identifier:
- Contains `github.com` or uses `#` prefix → GitHub, use `gh`
- Contains `gitlab.com` or uses `!` prefix → GitLab, use `glab`

If the identifier is ambiguous, ask the user to clarify.

---

## Step 2 — Fetch Change Request Data

### GitHub

```shell
gh pr view <ID> --repo <owner/repo> --json title,body,files,additions,deletions,commits,baseRefName,headRefName,author,labels,reviewRequests
gh pr diff <ID> --repo <owner/repo>
```

### GitLab

```shell
glab mr view <ID> --repo <group/project>
glab mr diff <ID> --repo <group/project>
```

### Auth Errors

If the CLI returns an authentication error:

- **GitHub**: tell the user to run `gh auth login` and authenticate, then retry.
- **GitLab**: tell the user to run `glab auth login` and authenticate, then retry.

Do not proceed until the data is successfully fetched.

---

## Step 3 — Fetch Ticket / Spec Context

Try sources in this order:

1. **Blitzit MCP** — if the user provided a Blitzit task name or ID, use the Blitzit MCP tools to search and retrieve the task details (title, notes, subtasks). If the MCP server is not available, inform the user and fall back to option 2 or 3.
2. **URL** — if the user provided a URL, fetch its content and extract the relevant requirements.
3. **Pasted text** — use the text as-is for context.

If none of the above is available, proceed without ticket context but note in the report that ticket context was not provided.

> **Future providers**: Linear, Jira, and others will be supported as additional ticket sources in future versions.

---

## Step 4 — Analyse Changes

With the diff, file list, commit messages, PR/MR description, and ticket context in hand:

1. **Classify each changed file** by its architectural role: model/entity, port/interface, adapter/implementation, use case/service, API endpoint, CLI command, configuration, migration, test, documentation.
2. **Map dependency chains** between changed files — which files depend on which, and in what direction.
3. **Identify new flows** introduced by the changes: new endpoints, new event handlers, new CLI commands, new background jobs, new conditional branches.
4. **Detect risky changes**:
   - Deleted or renamed public interfaces
   - Changes to security-sensitive code (auth, permissions, encryption, input validation)
   - Database migrations or schema changes
   - Modifications to shared utilities or base classes with wide blast radius
   - Changed error handling or retry logic
5. **Cross-reference with ticket requirements** to spot:
   - Missing requirements that are not addressed by any change
   - Scope creep — changes that go beyond what the ticket asks for

---

## Step 5 — Generate the Review Guide

Create a file named `pr<ID>-review-guide.md` (GitHub) or `mr<ID>-review-guide.md` (GitLab) in the current working directory.

Use this exact structure:

```
# <TYPE> #<ID> Review Guide — <repo-name>

## Summary

<1-2 paragraphs: what the ticket/issue is about and how the author tackled it in this change request. Mention the approach, not just the goal.>

## Flow Diagrams

<One or more Mermaid diagrams illustrating:>
<- New or modified request/data flows>
<- New endpoints or CLI commands and their call chains>
<- New conditional branches or state transitions>
<- How new components connect to existing ones>

## Review Order

<Numbered list of files ordered for maximum comprehension. Each entry has the file path and a short reason explaining why it should be reviewed at that position.>

<Ordering logic:>
<1. Domain models and types>
<2. Ports / interfaces>
<3. Adapters / implementations>
<4. Use cases and business logic>
<5. Entry points (API routes, CLI commands, event handlers)>
<6. Tests>
<7. Configuration and infrastructure>

## Attention Points

<Bulleted list of items the reviewer should scrutinise. Each entry has a risk level, a file reference, and a description of the concern.>

<Format:>
<- **[Risk: High]** `path/to/file:L10-L25` — description>
<- **[Risk: Medium]** `path/to/file:L42` — description>
<- **[Risk: Low]** `path/to/file` — description>
```

After writing the file, tell the user the file has been created and give a brief oral summary of the review order and the highest-risk attention points.
