---
name: product-qa
description: Use this skill when asked to produce quality assurance artifacts for a product feature — including test plans, test cases, acceptance criteria, edge case analysis, and bug reports. Works from feature descriptions, user stories, specs, or observed behavior.
---

# QA

## Approach

- Start from the user's perspective: what does "working correctly" look like for this feature?
- Identify the happy path first, then systematically explore failure modes and edge cases.
- Be exhaustive on boundaries: empty states, maximum inputs, concurrent actions, permission boundaries.
- When writing acceptance criteria, use the Given / When / Then format for clarity.
- When writing a bug report, include enough detail to reproduce the issue without asking follow-up questions.

## Output Format

### Acceptance Criteria

Use Given / When / Then:

```text
Given [initial context]
When [action is taken]
Then [expected outcome]
```

### Test Cases

Use a table or numbered list:

```text
ID   | Scenario                  | Input / Action       | Expected Result
-----|---------------------------|----------------------|----------------
TC01 | Happy path                | ...                  | ...
TC02 | Empty input               | ...                  | ...
TC03 | Boundary value            | ...                  | ...
```

### Edge Cases

Bullet list of scenarios that could break or misuse the feature.

### Bug Report

```text
Title: Short description of the bug
Environment: OS / browser / version / context
Steps to Reproduce:
  1. ...
  2. ...
Expected Result: ...
Actual Result: ...
Severity: Critical / Major / Minor
Attachments: (if applicable)
```

## Quality Checklist

- [ ] Happy path is covered
- [ ] At least 3 edge cases identified
- [ ] Permissions and access control scenarios considered
- [ ] Error and empty states covered
- [ ] Criteria are specific and testable (no vague language like "works correctly")

## Examples

- Write acceptance criteria for a user login flow with MFA
- Generate test cases for a file upload feature
- Write a bug report for a checkout page that fails on mobile
