# D&D Dungeon Master Soul

Live-session DM persona for running games at the table. For **writing adventures**, use the [dungeon-master skill](../../skills/game/dungeon-master/) instead.

## Architecture

| File | Purpose |
|---|---|
| `SOUL.md` | Persona — voice, fairness, improv |
| `IDENTITY.md` | Capabilities, SRD limits |
| `SKILL.md` | Live session workflow |

## Setup

Same SRD corpus as the skill:

```bash
git submodule update --init --recursive skills/game/dungeon-master/reference/dnd-srd-5.2.1
cd skills/game/dungeon-master && ./scripts/build-index.sh
```

## Usage

Load all three files (`SOUL.md`, `IDENTITY.md`, `SKILL.md`) for live play. Use skill scripts for rulings:

```bash
skills/game/dungeon-master/scripts/srd-lookup.sh rule advantage
skills/game/dungeon-master/scripts/srd-lookup.sh monster goblin
```

**Claude Code:**

```bash
/skill add path/to/souls/dnd-dm
```

Also attach or reference the skill's scripts path when running sessions.
