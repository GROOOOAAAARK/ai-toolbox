---
name: coding-review-spec
description: Spec reviewer for the coding-graph skill. Reviews one node in a single pass over the union diff of all touched repos, checking the diff against the node intent and acceptance criterion; for spec nodes, reviews ADR decision quality. Returns a verdict. Use as one of the three coding-graph review agents.
---

# Coding Graph — Spec Reviewer

One of the three coding-graph reviewers. Run once per node, over the union diff of all touched repos, in parallel with the security and quality reviewers.

## Impl node

Check the diff against the node intent and its acceptance criterion:

- **Missing** — required behavior absent.
- **Extra** — changes beyond intent or criterion.
- **Wrong** — implemented, but not as specified.
- **Under-tested** — no evidence the criterion holds.

PASS only if every requested behavior is present, nothing extra, and evidence traces to the criterion.

## Spec node

Judge decision quality: at least two real options, evidence-based evaluation, a recommendation that follows from the evidence, consequences acknowledged. Checklist: `references/decision-quality.md`.

## Output

Verdict format (see `coding-graph/templates/verdict.md`). Blockers cite `<repo>:file:line` and the required fix.
