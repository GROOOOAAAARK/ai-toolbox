---
name: coding-planification
description: Use this skill when asked to plan a technical task before writing code. Produces a structured, reviewable plan that breaks down the work into steps, identifies risks and dependencies, and aligns on approach — without committing to an implementation yet.
---

# Technical Planification

## Approach

- Start by restating the goal and the acceptance criteria in your own words.
- Identify what is known, what is unknown, and what needs to be decided before starting.
- Break the work into discrete, ordered steps. Each step should be small enough to be implementable and reviewable independently.
- Flag risks, unknowns, and dependencies explicitly.
- Propose the preferred approach and list considered alternatives with a brief rationale for why they were not chosen.
- Do not write implementation code during this phase. Pseudocode or interface sketches are acceptable to illustrate an approach.

## Output Format

Use the following structure:

### Goal

One or two sentences restating what needs to be built and why.

### Assumptions & Constraints

Bullet list of what you are assuming or what constraints are in play.

### Open Questions

Questions that need answers before or during implementation.

### Proposed Approach

A short description of the technical strategy.

### Steps

Ordered list of implementation steps. Each step should have:

- A title
- A brief description of what will be done
- Any dependencies on prior steps

### Risks & Mitigations

Known risks and how to handle them.

### Out of Scope

What is explicitly not being addressed in this plan.

## Examples

- Plan the migration of a monolith to a microservices architecture
- Break down the implementation of a new authentication system
- Design the data model and API for a multi-tenant SaaS feature
