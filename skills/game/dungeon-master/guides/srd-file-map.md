# SRD File Map (`dnd-srd-5.2.1`)

What to search where in the default reference corpus (`reference/dnd-srd-5.2.1/`). Use `./scripts/srd-lookup.sh` — do not read whole files.

## Corpus Files

| File | Size (approx) | Search here for |
|---|---|---|
| `character-creation.md` | 51 KB | Character creation steps, ability scores, starting equipment overview, leveling |
| `character-origins.md` | 17 KB | Backgrounds, species (races), origin traits — NPC/party identity |
| `classes.md` | 292 KB | 12 classes, subclasses, features, class spell lists — NPC buildouts |
| `equipment.md` | 71 KB | Mundane weapons, armor, gear, tools, services, mounts |
| `feats.md` | 7.5 KB | Feats, origin feats, general feats |
| `spells.md` | 319 KB | All spells A–Z — casters, traps, magic effects |
| `magic-items.md` | 239 KB | Magic items, artifacts, consumables — treasure and rewards |
| `playing-the-game.md` | 64 KB | Core rules: d20 tests, advantage, combat turns, damage, resting, movement |
| `gameplay-toolbox.md` | 50 KB | Chases, travel pace, hazards, traps, crafting, downtime |
| `monsters.md` | 19 KB | Stat block format, CR overview, building/modifying monsters |
| `monsters-A-Z.md` | 506 KB | Full bestiary — monster/NPC stat blocks by name |
| `animals.md` | 137 KB | Beasts, companions, mounts — wildlife encounters |
| `rules-glossary.md` | 72 KB | Conditions, actions, game terms, keyword definitions |

**Not in SRD:** non-SRD subclasses, Forgotten Realms lore, published adventures, full PHB/DMG/MM beyond SRD subset.

## Scenario Task → Where to Look

| Authoring task | Primary file(s) | Command |
|---|---|---|
| Pick encounter enemies | `monsters-A-Z.md` | `srd-lookup.sh monster <name>` |
| CR / difficulty | `monsters.md` + lookups | `srd-search.sh "challenge rating"` |
| Wildlife / beasts | `animals.md` | `srd-lookup.sh monster <beast>` |
| Treasure & loot | `magic-items.md` | `srd-lookup.sh item <name>` |
| Shop gear | `equipment.md` | `srd-lookup.sh gear <name>` |
| Traps & hazards | `gameplay-toolbox.md` | `srd-search.sh trap` |
| Travel & exploration | `gameplay-toolbox.md`, `playing-the-game.md` | `srd-search.sh "travel pace"` |
| Combat & actions | `playing-the-game.md` | `srd-lookup.sh rule <action>` |
| Conditions | `rules-glossary.md` | `srd-lookup.sh condition <name>` |
| Rule terms | `rules-glossary.md` | `srd-lookup.sh rule <term>` |
| NPC spells | `spells.md` | `srd-lookup.sh spell <name>` |
| NPC class | `classes.md` | `srd-lookup.sh class <name>` |
| Background / species | `character-origins.md` | `srd-lookup.sh origin <name>` |
| Custom monster design | `monsters.md` | read via search before homebrew |

## Lookup Type → File Routing

| Type | Primary file | Fallback |
|---|---|---|
| `monster` | `monsters-A-Z.md` | `animals.md` |
| `spell` | `spells.md` | — |
| `item` | `magic-items.md` | `equipment.md` |
| `gear` | `equipment.md` | — |
| `condition` | `rules-glossary.md` | — |
| `rule` | `rules-glossary.md` | `playing-the-game.md` |
| `class` | `classes.md` | — |
| `feat` | `feats.md` | — |
| `origin`, `background`, `species` | `character-origins.md` | — |

## Other References

When using `--ref <id>`, consult that reference's `files` and `lookup_types` in [manifest.yaml](../reference/manifest.yaml). File names may differ per corpus.
