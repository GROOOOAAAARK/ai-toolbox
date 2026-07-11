---
name: coding-review-guide
description: >
  Use this skill when asked for guidance on reviewing a pull request or merge request.
  Fetches PR/MR details and ticket context, analyses the changes against the codebase,
  and produces a structured markdown review guide with diagrams, a recommended file review
  order, requirements coverage, scope notes, and risk-classified attention-point cards.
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
4. **Detect risky changes** and classify each concern by subject and severity (🔴 Critical / 🟡 Major / 🟢 Minor / ⚪ Suggestion):

   | Subject | What to flag |
   |---------|-------------|
   | **Security** | auth, injection, secrets, permissions |
   | **Correctness** | logic bugs, edge cases, error paths |
   | **Performance** | hot paths, N+1, unbounded growth |
   | **Reliability** | retries, timeouts, idempotency, races |
   | **Data** | migrations, schema, backward compat |
   | **Contracts** | public API, breaking changes, shared interfaces |
   | **Testing** | missing coverage, brittle/misleading tests |
   | **Architecture** | layering violations, blast radius |
   | **Observability** | logging, metrics, tracing gaps |
   | **Scope** | ticket mismatch, scope creep |

   Common triggers across subjects:
   - Deleted or renamed public interfaces
   - Changes to security-sensitive code (auth, permissions, encryption, input validation)
   - Database migrations or schema changes
   - Modifications to shared utilities or base classes with wide blast radius
   - Changed error handling or retry logic

5. **Cross-reference with ticket requirements** to spot:
   - Missing requirements that are not addressed by any change
   - Partially addressed requirements
   - Scope creep — changes that go beyond what the ticket asks for

6. **Build Requirements Coverage and Scope Notes** from the cross-reference in step 5 — one table row per ticket requirement; one scope card per out-of-ticket change.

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

## Requirements Coverage

<One row per ticket requirement. Omit this section if no ticket context was provided.>

| Requirement | Status | Files |
|-------------|--------|-------|
| <from ticket> | ✅ Covered / ❌ Missing / ⚠️ Partial | `path` or — |

## Scope Notes

<Omit this entire section if no scope creep detected. Use blockquote cards — one per out-of-ticket change.>

> **🟡 Scope · Out of ticket**
> - **File:** `utils/format.ts`
> - **Why:** Refactor not mentioned in ticket — may be pre-existing cleanup or scope creep
> - **Check:** Ask author intent before deep review
>
> - [ ] Acknowledged

## Attention Points

<Blockquote cards grouped by risk level, then subject. One concern = one card.>

> 🔴 Critical — must verify before merge
> 🟡 Major — should verify
> 🟢 Minor — worth noting
> ⚪ Suggestion — optional improvement

### 🔴 Critical

#### Security

> **🔴 Critical · Security**
> **Rate limit missing on login**
>
> - **File:** `auth/middleware.ts:L42-L58`
> - **Why:** No rate limiting — brute-force vector on auth endpoint
> - **Check:** Confirm rate-limit middleware runs before handler
>
> - [ ] Verified

> **🔴 Critical · Data**
> **Destructive migration without rollback**
>
> - **File:** `migrations/003_drop_column.sql`
> - **Why:** Drops column with no down migration — data loss on rollback
> - **Check:** Verify backup exists and deploy order is documented
>
> - [ ] Verified

### 🟡 Major

#### Correctness

> **🟡 Major · Correctness**
> **Off-by-one in pagination**
>
> - **File:** `api/users.ts:L88`
> - **Why:** `page * limit` skips first result when page=0 coerced to 1
> - **Check:** Trace pagination with page=0 and page=1 inputs
>
> - [ ] Verified

### 🟢 Minor

<Omit entire ### block if no items.>

### ⚪ Suggestion

<Omit entire ### block if no items.>

<Attention Points rules:>
<- Order risk blocks: 🔴 → 🟡 → 🟢 → ⚪>
<- Within each risk block, order subjects alphabetically>
<- Omit empty #### Subject headers and empty ### Risk headers>
<- Within subject, sort cards by file path; blank line between cards>
<- Title = actionable noun phrase (5–10 words), not a full sentence>
<- Each card: header (emoji · subject), title, File/Why/Check fields, - [ ] Verified checkbox>
<- If zero attention points total: "_No specific concerns identified — proceed with standard review._">
```

After writing the file, tell the user the file has been created and give a brief oral summary of: the review order, Requirements Coverage gaps (❌/⚠️), and 🔴 Critical count by subject.

> For actual review findings after reading the code, use the `coding-review` skill.
