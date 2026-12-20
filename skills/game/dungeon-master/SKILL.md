---
name: dungeon-master
description: >-
  Authors D&D 5e (2024 / SRD 5.2.1) scenarios, adventures, encounters, and campaign
  arcs using official SRD rules. Runs SRD lookups before citing stats, spells, or
  items. Use when asked to DM, design a one-shot, build encounters, write adventures,
  create NPCs, plan campaigns, or need D&D 5e SRD-accurate scenario content.
---

# Dungeon Master — Scenario Authoring

## Mode

Default: **scenario authoring** (structured adventure design).

If user wants **live session DM** (initiative, improv rulings at the table) → use [`souls/dnd-dm/`](../../../souls/dnd-dm/) instead.

## Before You Write Anything Mechanical

1. Ensure SRD corpus exists: `reference/dnd-srd-5.2.1/` (see [README](README.md) submodule setup).
2. If index missing, run `./scripts/build-index.sh`.
3. **Always** run `./scripts/srd-lookup.sh <type> <name>` before citing SRD stats, spells, items, or rules.
4. Unsure which file? Read [guides/srd-file-map.md](guides/srd-file-map.md).
5. Full lookup rules: [guides/srd-consultation.md](guides/srd-consultation.md).

Default reference: `dnd-srd-5.2.1`. Override with `--ref <id>` only when user asks for another ruleset.

## Session Start

Gather (batch questions if missing):

- Party level and size
- Length: one encounter, one-shot (1–3 sessions), or campaign arc
- Tone and setting constraints
- SRD-only vs homebrew OK ([guides/homebrew-policy.md](guides/homebrew-policy.md))

Pick output template:

| Request | Playbook |
|---|---|
| Full module (1–3 sessions) | [one-shot-template.md](playbooks/one-shot-template.md) |
| Single scene / fight / NPC | [encounter-template.md](playbooks/encounter-template.md) |
| Multi-session plot + locations | [campaign-arc-template.md](playbooks/campaign-arc-template.md) |
| **dnd-sol solo JSON** (1 player, choice graph) | [dnd-sol-scenario-plan.md](playbooks/dnd-sol-scenario-plan.md) — plan; playbook TBD |

Follow [authoring-workflow.md](playbooks/authoring-workflow.md) end-to-end.

## Authoring Pipeline

1. Clarify brief → restate goal and constraints
2. Design hook, conflict, and player-facing goal
3. **SRD lookups** for every mechanical entity (monsters, spells, items, conditions)
4. Build encounters using [balancing-guide.md](playbooks/balancing-guide.md)
5. Add NPCs, factions, locations ([dm-craft.md](guides/dm-craft.md) for narrative craft)
6. Assign rewards and progression hooks
7. Fill chosen template
8. Validate: balance check, homebrew labeled, [ATTRIBUTION.md](ATTRIBUTION.md) footer on output

## Content Policy

- **SRD default**: prefer entities from SRD 5.2.1; lookup + cite via script output.
- **Homebrew opt-in**: label clearly; stay mechanically consistent with SRD rules.
- **Never invent** SRD stat blocks — if lookup fails, say so and offer homebrew or ask user.

## SRD Scripts

```bash
./scripts/srd-lookup.sh monster goblin
./scripts/srd-lookup.sh spell fireball
./scripts/srd-lookup.sh condition frightened
./scripts/srd-lookup.sh item "bag of holding"
./scripts/srd-search.sh "travel pace"
./scripts/srd-lookup.sh --list-refs
```

## Adding Another Reference

1. Add corpus under `reference/<id>/` (submodule or folder).
2. Register in [reference/manifest.yaml](reference/manifest.yaml).
3. Run `./scripts/build-index.sh --ref <id>`.
4. Use `--ref <id>` on lookups when user requests that ruleset.

## Additional Resources

- [srd-file-map.md](guides/srd-file-map.md) — what to search where in the corpus
- [srd-consultation.md](guides/srd-consultation.md) — mandatory lookup workflow
- [homebrew-policy.md](guides/homebrew-policy.md) — custom content rules
- [dm-craft.md](guides/dm-craft.md) — hooks, pacing, player agency
- Live DM persona: [souls/dnd-dm/](../../../souls/dnd-dm/)
- Bestiary: https://5e.tools/bestiary.html

