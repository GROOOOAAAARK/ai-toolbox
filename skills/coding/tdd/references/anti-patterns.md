# Test anti-patterns

Adapted from [`mattpocock/skills`](https://github.com/mattpocock/skills) `skills/engineering/tdd`, MIT. Use alongside the red-green loop.

- **Implementation-coupled** — mocks internal collaborators, tests private methods, or verifies through a side channel (querying the DB instead of the interface). Tell: the test breaks on refactor while behavior is unchanged.
- **Tautological** — the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`), so it passes by construction. Expected values must come from an independent source: a known-good literal, a worked example, the spec.
- **Horizontal slicing** — writing all tests first, then all implementation. Bulk tests verify *imagined* behavior and lock in structure before you understand the code. Work in vertical slices: one test → one implementation → repeat.

## Seams

Test at the public boundary (the seam), never internals. Agree the seams before writing tests — inside a node, the seams come from the brief; if the brief names none, stop and report rather than inventing them.
