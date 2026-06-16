# Encounter Balancing Guide

Heuristics for SRD 5.2.1 encounter design. **Always verify** CR and stats via lookup — do not rely on memory.

## Before Balancing

1. Confirm party **level** and **size** (4 PCs is default assumption).
2. Lookup `monsters.md` overview for CR framework:

```bash
./scripts/srd-search.sh "challenge rating"
./scripts/srd-lookup.sh rule "challenge rating"
```

3. Lookup each creature's actual stat block and CR from script output.

## Difficulty Targets (2024 rules)

Use as starting points; adjust for terrain, surprise, and party optimization:

| Difficulty | Guideline |
|---|---|
| Easy | Warm-up; resource-light |
| Medium | Standard challenge; some resource use |
| Hard | Serious threat; may spend spells/HP |
| Deadly | High risk; party may need rest after |

For a **4-character party at level N**, a single moderate encounter often uses creatures whose total CR is roughly **½ to 1× party level** as a loose starting point — then adjust for action economy (multiple weaker foes vs one strong foe).

## Action Economy

- **Multiple enemies** → more actions against party; lower individual CR often still dangerous.
- **Solo boss** → add minions, lair actions, or terrain if action economy feels flat.
- **Legendary / recharge abilities** — confirm in stat block lookup.

## Environment

- Difficult terrain, cover, and hazards shift difficulty without changing CR.
- Traps: lookup in `gameplay-toolbox.md` via search.

## Pacing

- **Short adventure**: 1–2 significant encounters + roleplay/exploration.
- **One-shot**: 3–5 encounters across acts with varied types.
- **Campaign session**: 1–2 combat encounters often enough; avoid combat-only sessions.

## Scaling

Document in template:

- **Easier**: reduce numbers, remove reinforcement wave, grant environmental help
- **Harder**: add terrain disadvantage, time pressure, or secondary objective

## When Homebrew Stats

If SRD creature doesn't fit:

- Start from nearest SRD lookup as baseline
- Label **Homebrew** section
- Keep CR-ish math consistent with party level
- Do not label as official SRD
