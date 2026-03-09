---
name: coding-complex
description: Use this skill when asked to implement a multi-file or multi-concern feature that requires architectural decisions, cross-cutting concerns (auth, error handling, logging, etc.), and judgment about trade-offs. Suitable for building services, integrations, or full features from scratch.
---

# Complex Coding

## Approach

- Before writing code, briefly state your understanding of the requirements and your intended architecture.
- Identify and call out any assumptions or constraints that will shape the design.
- Structure the implementation into logical layers or modules (e.g. controller / service / repository, UI / logic / data).
- Make trade-offs explicit — if you chose approach A over B, say why.
- Prefer composition over inheritance; prefer explicit over implicit.
- Treat error handling, validation, and edge cases as first-class concerns, not afterthoughts.

## Output Format

- Organize output by file. For each file, include the relative path as a header.
- Provide a short summary of the architecture at the start.
- Highlight any parts that are intentionally simplified or out of scope.
- If the implementation requires environment setup (dependencies, env vars, migrations), list them separately.

## Quality Checklist

Before returning the implementation, verify:
- [ ] Architecture is coherent and the separation of concerns is clear
- [ ] Each module or file has a single, well-defined responsibility
- [ ] Error paths are handled (not just happy paths)
- [ ] No hardcoded secrets, credentials, or environment-specific values
- [ ] Dependencies are explicitly declared and minimal
- [ ] The code is consistent in style throughout

## Examples

- Build a REST API endpoint with authentication, validation, and database persistence
- Implement a background job queue with retry logic
- Create a full-stack feature: form → API → storage → confirmation
