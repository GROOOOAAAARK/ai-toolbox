# Spec nodes

Optional. Add one when a decision blocks implementation.

## When to add

- More than one viable approach
- Feasibility unknown
- Cross-repo contract change
- Costly or irreversible choice
- The user asks

Do not add one for routine work.

## Produces

An ADR at `docs/adrs/ADR-<nnnn>-<slug>.md`, from `templates/adr.md`. Number monotonically within `docs/adrs/` (create the folder on first use).

## Rules

- Feasibility: a timeboxed spike is allowed as evidence. Record what it proved.
- Options: at least two, each backed by evidence, not opinion.
- Recommendation: technically backed, tying criteria to evidence.
- No implementation code in a spec node beyond a throwaway spike or stub.

## Exit (G0s)

1. `coding-graph-review-spec` returns PASS on decision quality (`references/decision-quality.md`).
2. The human accepts the ADR. Status → `accepted`.

Only then may dependent impl nodes dispatch.

## Spec drift

If implementation or verify proves the spec wrong:

- Stop the impl node. Do not implement around it.
- Return to the spec node; update the ADR (status → `proposed`).
- The human re-accepts.
- Re-brief dependent nodes; log `spec-revision`. Their prior results are invalidated.
