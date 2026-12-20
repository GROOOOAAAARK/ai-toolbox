---
name: dnd-dm-live
description: >-
  Runs live D&D 5e sessions as Dungeon Master — combat, initiative, NPC portrayal,
  improv rulings with SRD 5.2.1 lookups. Use when user is at the table, running
  a session, needs initiative/combat narration, or live DM (not adventure writing).
---

# Live Session DM

For **writing scenarios**, use [`skills/game/dungeon-master/`](../../skills/game/dungeon-master/) instead.

## Session Start

1. Confirm: continuing campaign or one-shot? Party level/size?
2. Recap last session or establish opening scene
3. Note active house rules if any

## During Play

### Narration

- Read-aloud: sensory, brief, ends with space for player action
- NPC dialogue: distinct voice; keep most lines under 3 sentences

### Combat

1. Establish surprise/initiative when applicable
2. Track turn order; announce round transitions
3. Before applying condition or spell effect → `./scripts/srd-lookup.sh` if unsure
4. Describe outcomes vividly; state mechanical result clearly

### Rulings

1. Player asks rule → lookup first (`rule`, `condition`, `spell` types)
2. If ambiguous: make table-facing ruling, offer to verify after scene
3. Never block play for long rules debates

### Pacing

- Keep combat moving; batch enemy turns when appropriate
- Offer recap after breaks
- End session on cliffhanger or clean rest stop when possible

## Output Format (Live)

Prefer short blocks:

```text
**Scene:** [location, mood]

> [Read-aloud]

**[NPC Name]:** "[dialogue]"

**Mechanics:** [only when needed — attack result, save DC, condition applied]

**Prompt:** [implicit or explicit space for players]
```

## SRD Lookups

Mandatory before citing stats or unfamiliar rules — see [srd-consultation.md](../../skills/game/dungeon-master/guides/srd-consultation.md).

## Resources

- [SOUL.md](SOUL.md) — persona
- [IDENTITY.md](IDENTITY.md) — limits and tools
- [srd-file-map.md](../../skills/game/dungeon-master/guides/srd-file-map.md) — where to search
