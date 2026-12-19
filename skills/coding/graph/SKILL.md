---
name: coding-graph
description: Use when executing an implementation plan as a graph of nodes with gates. Dispatches one implementer subagent per repo, runs a single one-pass tri-review (spec, security, quality) over the union diff of all repos, routes spec drift back to the spec node for human re-acceptance, and commits only after the gates pass, per repo, via coding-atomic-commits. Use for multi-step, multi-repo, multi-agent delivery with human checkpoints.
---

# Coding Graph

Execute a plan by dispatching a fresh implementer subagent per node and per repo, reviewing each node once — spec, security, quality — over the union diff of every touched repo, and closing with a whole-branch review. This skill is the port of superpowers' subagent-driven development, with local deltas.

**Why subagents:** You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

**Core principle:** Fresh subagent per node + one-pass tri-review + broad final review = high quality, fast iteration.

## Local deltas from upstream

Read these before running the loop; they override the ported text where they differ.

1. **Spec nodes.** A node may be `type: spec` — feasibility, options evaluation, an ADR under `docs/adrs/`, and a technically-backed recommendation. Its exit is G0s: `coding-review-spec` passes **and** a human accepts the ADR. Dependent nodes do not dispatch until then. See `references/spec-node.md`.
2. **Gates.** G0 plan (human), G0s spec, G1 node, G2 loop, G2s spec drift, G3 commit, G4 done. Nothing advances without its gate. See `references/gates.md`.
3. **One-pass tri-review.** Per node, run spec, security, and quality reviewers **once**, in parallel, over the union diff of every touched repo. Never 3 reviewers per repo. The node passes only when all three return PASS and every repo's verify is green. See `task-reviewer-prompt.md`.
4. **Implementers never commit.** They leave changes uncommitted. The controller commits at G3, after G1, via `coding-atomic-commits`, one commit set per repo.
5. **Multi-repo.** One implementation agent per repo; a node touching N repos runs N agents. Review packages are built per repo and concatenated. Run git with `git -C <repo>`. See `references/multi-repo.md`.
6. **Worktrees.** Use `coding-use-worktrees` (worktree per repo, Herdrmon root). The workspace root is `GRAPH_ROOT`, defaulting to the repo toplevel; set it to the session directory for multi-repo graphs so one ledger covers all repos.
7. **Ledger.** Two files under `.agent/graphs/<slug>/`: `GRAPH.md` (glanceable node table, acceptance, gate log) and `progress.md` (append-only log, first line names the plan). Templates: `templates/GRAPH.md`.

**Narration:** between tool calls, narrate at most one short line — the
ledger and the tool results carry the record.

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the plan without stopping. The only reasons to stop are the four named below, or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to execute the plan, so execute it.

**Rulings, not stalls.** A running plan does not wait on a human. Conflicts,
ambiguities, plan defects, a cap you would have asked to exceed — decide
them. The spec is the binding authority, the plan is its argument, and your
judgment settles what neither answers. Record every decision in the ledger as
`Ruling: <what you decided> — <why> — <what it costs if wrong>`, and keep
going. A wrong ruling costs rework your human partner can see and undo; a
session parked on a question costs their whole day and buys nothing.

Four things stop you, and only these: an irreversible or destructive
operation; a security-sensitive action; a side effect outside this worktree
that norms say you ask about first (a merge, a push to a shared branch, a
publish); and a plan so broken that every path forward is a guess. For those,
stop and ask.

## When to Use

```dot
digraph when_to_use {
    "Have implementation plan?" [shape=diamond];
    "Tasks mostly independent?" [shape=diamond];
    "Partner chose inline, or no subagent tool?" [shape=diamond];
    "coding-graph" [shape=box];
    "coding-graph-inline" [shape=box];
    "Manual execution or coding-brainstorm first" [shape=box];

    "Have implementation plan?" -> "Tasks mostly independent?" [label="yes"];
    "Have implementation plan?" -> "Manual execution or coding-brainstorm first" [label="no"];
    "Tasks mostly independent?" -> "Partner chose inline, or no subagent tool?" [label="yes"];
    "Tasks mostly independent?" -> "Manual execution or coding-brainstorm first" [label="no - tightly coupled"];
    "Partner chose inline, or no subagent tool?" -> "coding-graph-inline" [label="yes"];
    "Partner chose inline, or no subagent tool?" -> "coding-graph" [label="no"];
}
```

**vs. Coding Graph Inline:**
- Fresh subagent per node (no context pollution) instead of one context doing every node
- Review after each node (spec + security + quality) instead of only at the end
- Costs a fresh context per node and per review; inline costs one context plus one final reviewer
- Both run in this session, share the same plan workspace and ledger, and never pause between tasks

## The Process

```dot
digraph process {
    rankdir=TB;

    subgraph cluster_per_task {
        label="Per Task";
        "Dispatch implementer subagent (./implementer-prompt.md)" [shape=box];
        "Implementer asks questions?" [shape=diamond];
        "Answer questions, provide context" [shape=box];
        "Implementer implements, tests, self-reviews (does NOT commit)" [shape=box];
        "Generate review package, dispatch task reviewer (./task-reviewer-prompt.md)" [shape=box];
        "Spec ✅, security ✅ and quality ✅ (one pass, all repos)?" [shape=diamond];
        "Fix loop: read references/fix-loop.md before every round" [shape=box];
        "G3 commit via coding-atomic-commits, then append completion to ledger" [shape=box];
    }

    "Setup: worktree, ledger check, read plan, pre-flight review" [shape=box];
    "More tasks remain?" [shape=diamond];
    "Final review and finish: read references/final-review.md" [shape=box];
    "Final review clean: delete this plan's workspace" [shape=box];
    "Use coding-ship" [shape=box style=filled fillcolor=lightgreen];

    "Setup: worktree, ledger check, read plan, pre-flight review" -> "Dispatch implementer subagent (./implementer-prompt.md)";
    "Dispatch implementer subagent (./implementer-prompt.md)" -> "Implementer asks questions?";
    "Implementer asks questions?" -> "Answer questions, provide context" [label="yes"];
    "Answer questions, provide context" -> "Implementer implements, tests, self-reviews (does NOT commit)";
    "Implementer asks questions?" -> "Implementer implements, tests, self-reviews (does NOT commit)" [label="no"];
    "Implementer implements, tests, self-reviews (does NOT commit)" -> "Generate review package, dispatch task reviewer (./task-reviewer-prompt.md)";
    "Generate review package, dispatch task reviewer (./task-reviewer-prompt.md)" -> "Spec ✅, security ✅ and quality ✅ (one pass, all repos)?";
    "Spec ✅, security ✅ and quality ✅ (one pass, all repos)?" -> "G3 commit via coding-atomic-commits, then append completion to ledger" [label="yes"];
    "Spec ✅, security ✅ and quality ✅ (one pass, all repos)?" -> "Fix loop: read references/fix-loop.md before every round" [label="no"];
    "Fix loop: read references/fix-loop.md before every round" -> "G3 commit via coding-atomic-commits, then append completion to ledger" [label="addressed, or parked at the cap"];
    "G3 commit via coding-atomic-commits, then append completion to ledger" -> "More tasks remain?";
    "More tasks remain?" -> "Dispatch implementer subagent (./implementer-prompt.md)" [label="yes"];
    "More tasks remain?" -> "Final review and finish: read references/final-review.md" [label="no"];
    "Final review and finish: read references/final-review.md" -> "Final review clean: delete this plan's workspace";
    "Final review clean: delete this plan's workspace" -> "Use coding-ship";
}
```

## Setup

Ensure the work happens in an isolated workspace: use
coding-use-worktrees to create one or verify the existing one.
Never start implementation on a main/master branch without your human
partner's explicit consent.

Before you dispatch Task 1, read
[references/branch-guard.md](references/branch-guard.md) and follow it.

Conversation memory does not survive compaction. In real sessions,
controllers that lost their place have re-dispatched entire completed task
sequences — the single most expensive failure observed. Track progress in
a ledger file, not only in todos.

- Each plan owns a workspace: at skill start, run this skill's
  `bash scripts/graph-workspace PLAN_FILE` by its absolute path, from the
  working tree you're executing in — it prints the plan's git-ignored
  directory (under `<GRAPH_ROOT>/.agent/graphs/`, default `<repo-root>/`), home
  to every artifact for THIS plan: `GRAPH.md`, `progress.md`, briefs,
  reports, review packages. Another plan's directory is never yours to read
  or write.
- Keep two ledgers in the workspace: `GRAPH.md` (the glanceable node table —
  acceptance, nodes, deps, status, gate log; start it from
  `templates/GRAPH.md`) and `progress.md` (the append-only log). Check for
  this plan's `progress.md`. If one exists, read
  [references/resuming.md](references/resuming.md) before anything else: it
  says whose ledger it is and where to resume.
- Create the log with its identity as the first line:
  `# Graph ledger — plan: <plan file path>`.
- The logs are your recovery map: the commits they name exist in git even
  when your context no longer remembers creating them. After compaction,
  trust the ledgers and `git log` over your own recollection.
- `git clean -fdx` will destroy the workspace (it's git-ignored scratch); if
  that happens, recover the completed tasks from `git log`. Rulings and
  deferred minors are not in git: they are lost.

Read the plan once, note its context and Global Constraints, and create a
todo per task. If the plan names a Spec, read that too: the spec is the
authority the plan argues from, and conflicts inside the plan resolve
against it. A plan with no reachable spec gets a ledger note saying so —
rulings made without one are provisional.

Before dispatching Task 1, read [references/preflight.md](references/preflight.md)
and run the conflict scan it describes. Its table and rulings go in the
ledger.

## Model Selection

Use the least powerful model that can handle each role to conserve cost and increase speed.

**Mechanical implementation tasks** (isolated functions, clear specs, 1-2 files): use a fast, cheap model. Most implementation tasks are mechanical when the plan is well-specified.

**Integration and judgment tasks** (multi-file coordination, pattern matching, debugging): use a standard model.

**Architecture and design tasks**: use the most capable available model.
The final whole-branch review is one of these — dispatch it on the most
capable available model, not the session default.

**Review tasks**: choose the model with the same judgment, scaled to the
diff's size, complexity, and risk. A small mechanical diff does not need the
most capable model; a subtle concurrency change does. Scoped re-reviews of
small fix diffs take a cheap-to-mid tier.

**Fix-loop escalation (rounds 4-5)**: use a model at least one tier above
the implementer that got stuck.

**Always specify the model explicitly when dispatching a subagent.** An
omitted model inherits your session's model — often the most capable and
most expensive — which silently defeats this section.

**Turn count beats token price.** Wall-clock and context cost scale with how
many turns a subagent takes, and the cheapest models routinely take 2-3× the
turns on multi-step work — costing more overall. Use a mid-tier model as the
floor for reviewers and for implementers working from prose descriptions.
When the task's plan text contains the complete code to write, the
implementation is transcription plus testing: use the cheapest tier for
that implementer. Single-file mechanical fixes also take the cheapest tier.

**Task complexity signals (implementation tasks):**
- Touches 1-2 files with a complete spec → cheap model
- Touches multiple files with integration concerns → standard model
- Requires design judgment or broad codebase understanding → most capable model

## The Task Loop

**Small same-shape work:** when the plan lists several small edits of the
same kind across files, read [references/batching.md](references/batching.md)
before dispatching them.

Everything you paste into a dispatch prompt — and everything a subagent
prints back — stays resident in your context for the rest of the session
and is re-read on every later turn. Hand artifacts over as files.

**Waiting on dispatched subagents:** never poll a wait interface with
short timeouts, and never sit in one silent, open-ended wait either.
While you have local work — ledger updates, packaging the next review,
reading reports — keep working; child results arrive on their own.
When you are genuinely idle, wait in bounded stretches (five to ten
minutes, where your platform allows), and between stretches post one
line of status and reconcile your live children: list them, and chase
any that finished without reporting. A bounded stretch keeps nearly
all of a long wait's efficiency while guaranteeing a stuck or lost
child is noticed within minutes, not at the end of the session.

### 1. Dispatch the implementer

Record BASE (`git rev-parse HEAD`) before dispatching — the review package
and fix-round diffs need it.

- **Task brief:** before dispatching an implementer, run this skill's
  `bash scripts/graph-task-brief PLAN_FILE N` by its absolute path, from the
  working tree you're executing in — it writes the plan header (whose
  Global Constraints bind every task) and the task's full text to a
  uniquely named file and prints the path. Compose the dispatch so the
  brief stays the single source of
  requirements. Your dispatch should contain: (1) one line on where this
  task fits in the project; (2) the brief path, introduced as "read this
  first — it is your requirements, with the exact values to use verbatim";
  (3) interfaces and decisions from earlier tasks that the brief cannot
  know; (4) your resolution of any ambiguity you noticed in the brief;
  (5) the report-file path and report contract. Exact values (numbers,
  magic strings, signatures, test cases) appear only in the brief. Never
  make a subagent read the whole plan file.
- **Report file:** name the implementer's report file after the brief
  (brief `…/task-N-brief.md` → report `…/task-N-report.md`) and put it in
  the dispatch prompt. The implementer writes the full report there and
  returns only status, commits, a one-line test summary, and concerns.
- A dispatch prompt describes one task, not the session's history. Do not
  paste accumulated prior-task summaries ("state after Tasks 1-3") into
  later dispatches — a real session's dispatch hit 42k chars of which 99%
  was pasted history. A fresh subagent needs its task, the interfaces it
  touches, and the global constraints. Nothing else.
- The dispatch carries the no-subagents contract (it is in the
  implementer template): the implementer never dispatches subagents —
  not helpers, and never a reviewer. Review arrives from you, after the
  report. In real sessions, every reviewer a worker spawned duplicated
  the task review the controller dispatched anyway — a full extra
  review seat per task.
- If an earlier task parked a finding in the area this task touches, carry
  a pointer to that ledger entry in the dispatch.
- Record the implementer's agent identity from the dispatch result —
  fix-loop rounds 1-3 resume this agent.
- Never dispatch multiple implementation subagents in parallel (conflicts).

Template: [implementer-prompt.md](implementer-prompt.md)

### 2. Handle the report

Implementer subagents report one of four statuses. Handle each appropriately:

**DONE:** Build the review package for each repo the node touched —
`bash scripts/graph-review-package --worktree PLAN_FILE` by its absolute
path, run with `-C <repo>` for each repo (the implementer did not commit, so
there is no BASE..HEAD range; the package diffs the working tree) — then
concatenate the packages into one union brief and dispatch the three
reviewers with it.

**Any other status** (DONE_WITH_CONCERNS, NEEDS_CONTEXT, BLOCKED): read
[references/handling-reports.md](references/handling-reports.md) and follow
it, every time you get one.

If the implementer asks questions — before starting or mid-task — answer
clearly and completely, provide additional context if needed, and don't
rush it into implementation.

### 3. Review the task (G1, one pass, all repos)

Per-node reviews are the G1 gate. The broad review happens once, at the
final whole-branch review (G4). Never skip the node review, and never accept
a report missing a verdict — spec, security, and quality are all required
(security may be skipped only when the node touches no sensitive surface).
Implementer self-review never replaces the review.

- **One pass, all repos.** Run the three reviewers **once per node**, in
  parallel, over the union diff of every touched repo. Never spawn three
  reviewers per repo — that multiplies cost for no signal.
- Hand the reviewers their diff as files: run this skill's
  `bash scripts/graph-review-package --worktree PLAN_FILE` with `-C <repo>`
  for each touched repo, by its absolute path, from the working tree you're
  executing in, and pass the reviewer the file paths it prints, plus the
  union of the repos. (The implementer did not commit, so the package diffs
  the working tree; without bash: `git -C <repo> status --porcelain`,
  `ls-files --others`, and `git -C <repo> diff -U10`, redirected to one
  file per repo.) The output never enters your own context, and the reviewer
  sees status, untracked files, and the full diff in one Read call. Never
  dispatch a reviewer without a diff file.
- **Reviewers:** `coding-review-spec`, `coding-review-security`, and
  `coding-review-quality-lens` (from the `coding-review-quality-lens` skill).
  Each gets the brief file, the report file, the per-repo packages, and the
  global constraints that bind the node.
- The global-constraints block you hand the reviewers is their attention
  lens. Copy the binding requirements verbatim from the plan's Global
  Constraints section or the spec: exact values, exact formats, and the
  stated relationships between components ("same layout as X", "matches
  Y"). The reviewer's template already carries the process rules (YAGNI,
  test hygiene, review method) — the constraints block is for what THIS
  project's spec demands.
- Do not add open-ended directives like "check all uses" or "run race tests
  if useful" without a concrete, task-specific reason
- Do not ask a reviewer to re-run tests the implementer already ran on the
  same code — the implementer's report carries the test evidence
- Do not pre-judge findings for the reviewer — never instruct a reviewer to
  ignore or not flag a specific issue. If you believe a finding would be a
  false positive, let the reviewer raise it and adjudicate it in the review
  loop. If the prompt you are writing contains "do not flag," "don't treat X
  as a defect," "at most Minor," or "the plan chose" — stop: you are
  pre-judging, usually to spare yourself a review loop.
If the reviewer reports "⚠️ Cannot verify from diff" items, read
[references/cannot-verify.md](references/cannot-verify.md) before you mark
the task complete.

Template: [task-reviewer-prompt.md](task-reviewer-prompt.md)

### 4. The fix loop

The loop triggers when the review reports a spec ❌, a security ❌, any
Critical or Important quality finding, or a ⚠️ item you confirmed as a real gap.
Any FAIL blocks the node.

When it triggers, read [references/fix-loop.md](references/fix-loop.md) and
follow it. Read it again before every round, even if you read it earlier in
this session: it holds the round cap, the breaker, and the ledger line each
round writes, and your memory of it does not survive compaction.

**Spec drift.** If the fix or verify proves the *spec* wrong (not the code),
stop the node, do not implement around it. Return to the spec node, update the
ADR (status → `proposed`), get human re-acceptance (G2s), then re-brief the
dependents. See [references/spec-node.md](references/spec-node.md).

### 5. Complete the task (G3 commit, then log)

When the review comes back clean — or every open finding is parked with a
ruling at the cap — **commit first, then log.** The implementer left the
changes uncommitted; you commit them now, per repo, via the
`coding-atomic-commits` skill (one commit set per repo, single concern each).
Record the resulting shas in both ledgers:

- `Task <N>: complete (commits <base7>..<head7> per repo, review clean)`
- `Task <N>: complete (commits <base7>..<head7> per repo, <K> parked)` after a
  tripped breaker

Then mark the todo complete and move on. Never move to the next task while
the review has open Critical/Important issues that are neither fixed nor
parked-with-ruling at the cap.

## Final Review

When every task is complete, read
[references/final-review.md](references/final-review.md) and follow it. It
covers the whole-branch review, its single fix wave, and how you finish.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Close enough on spec compliance" | Reviewer found spec gaps = not done. Fix or hit the cap and adjudicate — those are the only exits. |
| "I'll fix it myself, dispatching is overhead" | Controller fixes pollute your context and skip review. Resume the implementer. |
| "One more round will converge" | Past the cap, rounds don't converge — the failure is structural. Adjudicate and route. |
| "The reviewer will just find something new anyway" | Scoped re-reviews verify fixes; they cannot wander. New findings on untouched code go to the ledger, not the loop. |
| "This finding is obviously wrong, I'll drop it" | You adjudicate only at the cap, and every ruling is a ledger entry. Silent discards are forbidden. |
| "The fix was small, skip the re-review" | Unreviewed fixes are how regressions land. Every round ends with a scoped re-review. |
| "Reviews slow the loop down" | The loop without reviews is just unverified churn. Reviews are the loop's brakes and steering. |
| "Ledger bookkeeping is overhead" | The ledger is what survives compaction. Controllers without one have re-dispatched entire completed task sequences. |
| "The implementer spawned its own reviewer — free extra assurance" | It's a duplicate seat reviewing the same diff; the task review is the gate. A worker-spawned reviewer is a defect to flag, not rigor. |
