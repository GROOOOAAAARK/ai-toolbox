---
name: product-feature-design
description: Use this skill when asked to design a product feature from scratch or flesh out an existing idea into a full specification. Produces structured PRD-style output covering problem framing, user stories, functional requirements, edge cases, and success metrics — ready for engineering and design handoff.
---

# Feature Design

## Approach

- Start with the problem, not the solution. Make sure the "why" is clear before defining the "what".
- Ground the feature in user needs: who is this for, what job are they trying to get done, what are they struggling with today?
- Define success before defining the feature. What metric or outcome will tell us this worked?
- Keep the spec as simple as possible. Avoid over-specifying implementation details — leave room for engineering judgment.
- Identify what is explicitly out of scope for this version to prevent scope creep.

## Output Format

### Problem Statement

What problem are we solving? For whom? What is the cost of not solving it?

### Target Users

Who will use this feature? (user persona or segment, not everyone)

### User Stories

```text
As a [type of user], I want to [action], so that [outcome].
```

List 2–5 core user stories.

### Proposed Solution

A narrative description of the feature. What does it do? How does it work at a high level? Avoid UI prescription unless necessary.

### Functional Requirements

Numbered list of specific behaviors the feature must support:

```text
1. The system must allow users to...
2. When [condition], the system should...
3. Users must not be able to...
```

### Non-Functional Requirements

Performance, security, accessibility, or compliance constraints.

### Edge Cases & Considerations

Scenarios that need special handling.

### Out of Scope (v1)

What is explicitly not included in this version.

### Success Metrics

How will we know this feature is working?

```text
- Metric 1: ...
- Metric 2: ...
```

### Open Questions

Unresolved decisions that need input from engineering, design, or leadership.

## Examples

- Write a PRD for an in-app notification system
- Design a "guest checkout" flow for an e-commerce product
- Spec out a CSV export feature for a data dashboard
