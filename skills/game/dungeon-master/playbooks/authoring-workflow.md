# Authoring Workflow

End-to-end pipeline for scenario design. Follow in order unless user provides a complete brief.

## Checklist

```
- [ ] Brief clarified (level, length, tone, setting)
- [ ] Template selected
- [ ] Hook and central conflict defined
- [ ] SRD lookups completed for all mechanical content
- [ ] Encounters balanced for party
- [ ] NPCs and factions sketched
- [ ] Rewards and hooks assigned
- [ ] Output filled in template
- [ ] Homebrew labeled; attribution appended
```

## Step 1 — Clarify Brief

Restate:

- **Goal**: what experience should players have?
- **Constraints**: level, party size, session count, content boundaries
- **Tone**: horror, comedy, heroic, political, etc.
- **Setting**: generic fantasy, user world, or established module context

If critical info missing, ask in one batch.

## Step 2 — Design Hook and Conflict

- **Hook**: why players care now (threat, mystery, deadline, patron)
- **Conflict**: who opposes them and what they want
- **Player agency**: at least two meaningful approaches (combat, social, stealth, negotiation)

See [dm-craft.md](../guides/dm-craft.md) for narrative craft.

## Step 3 — SRD Lookups

Before writing stat blocks, loot, or spell effects:

```bash
./scripts/srd-lookup.sh monster <name>
./scripts/srd-lookup.sh spell <name>
./scripts/srd-lookup.sh item <name>
```

Use [srd-file-map.md](../guides/srd-file-map.md) when unsure which type/file.

Never paste stats from memory. If lookup fails → homebrew block or ask user.

## Step 4 — Build Encounters

For each encounter:

- Purpose in story (not filler combat)
- Enemies from SRD lookups (or labeled homebrew)
- Terrain and environmental factors
- Difficulty check vs party ([balancing-guide.md](balancing-guide.md))

Consult `monsters.md` guidance via search before custom stat blocks:

```bash
./scripts/srd-search.sh "challenge rating"
```

## Step 5 — NPCs and Factions

Per major NPC:

- Role in plot
- Species/background (SRD lookup if using SRD origins)
- Motivation and secret
- Stat block or reference (SRD monster or simplified stat)

## Step 6 — Rewards and Progression

- Treasure tied to tone and level ([magic-items.md](../reference/dnd-srd-5.2.1/magic-items.md) via lookup)
- Story rewards: allies, information, access
- Hooks to next session or arc beat

## Step 7 — Fill Template

Use the template matching scope:

- [one-shot-template.md](one-shot-template.md)
- [encounter-template.md](encounter-template.md)
- [campaign-arc-template.md](campaign-arc-template.md)

## Step 8 — Validate

- Every SRD entity was looked up (not invented)
- Homebrew in dedicated sections
- Encounter difficulty plausible for stated party level
- [ATTRIBUTION.md](../ATTRIBUTION.md) footer on deliverable
