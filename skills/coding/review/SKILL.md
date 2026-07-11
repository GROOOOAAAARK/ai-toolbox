---
name: coding-review
description: Use this skill when asked to review code. Produces structured, actionable feedback covering correctness, security, performance, readability, and best practices. Can be used for pull requests, diffs, individual files, or AI-generated code.
---

# Code Review

## Approach

- Read all provided code before writing any feedback.
- Prioritize findings by severity: 🔴 Critical (must fix) → 🟡 Major (should fix) → 🟢 Minor (nice to fix) → ⚪ Suggestion (optional improvement).
- Be specific: reference line numbers, variable names, or code blocks. Vague feedback is not actionable.
- Explain *why* something is a problem, not just *what* the problem is.
- Acknowledge good patterns when they are present — a review is not only about what's wrong.
- Respect the existing language, framework, and style of the codebase unless the task explicitly involves changing them.

## Review Dimensions

For each piece of code, evaluate:

**Correctness**
- Does the code do what it claims to do?
- Are edge cases and error paths handled?
- Are there off-by-one errors, null/undefined access risks, or type mismatches?

**Security**
- Are there injection risks (SQL, command, XSS, etc.)?
- Are secrets or credentials handled safely?
- Is input validated and sanitized?
- Are permissions and authorization checks in place?

**Performance**
- Are there unnecessary loops, redundant queries, or expensive operations in hot paths?
- Are there memory leaks or unbounded data structures?

**Readability & Maintainability**
- Is the code easy to understand without excessive comments?
- Are names (variables, functions, classes) clear and consistent?
- Is there dead code, commented-out blocks, or TODO items that need addressing?

**Best Practices**
- Does the code follow idiomatic patterns for the language and framework?
- Are dependencies and imports appropriate and minimal?

## Output Format

Group findings by severity. For each finding:

```
🔴 Critical — Short title
Location: <file>:<line> or description
Issue: What is wrong and why it matters.
Suggestion: How to fix it, with a code snippet if helpful.
```

Severity labels: 🔴 Critical · 🟡 Major · 🟢 Minor · ⚪ Suggestion

End with a short summary paragraph.

> For pre-review structure (reading order, flow diagrams, attention map), use the `coding-review-guide` skill.

## Examples

- Review a pull request adding a new API endpoint
- Audit a module for security vulnerabilities before a production deploy
- Provide feedback on AI-generated code before it is committed
