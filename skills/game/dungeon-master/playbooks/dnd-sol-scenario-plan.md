# dnd-sol Solo Scenario Playbook — Build Plan

Plan for extending the **dungeon-master** skill to author solo adventures for [dnd-sol](https://github.com/thomas_grk/dnd_sol) (path: `~/Work/Perso/Code/dnd_sol`). Output: JSON matching the mock adventure graph format.

**Status:** planned — not implemented yet.

---

## Goal

DM skill produces **one-player, limited-choice** adventures as JSON:

- Branching narrative (`Adventure` + `AdventureStep` graph)
- Dice-gated actions (`dice_roll_params`)
- Stat-gated actions (`requirements.stats` — absolute floors)
- Combat via dedicated encounter types (not step-graph loops)
- Hard death on combat defeat

Target consumer: `dnd_sol/src/assets/mocks/adventures.ts` shape (today TS; deliverable = JSON).

---

## Agreed Design (grill-me)

| Decision | Choice |
|----------|--------|
| Scope | Medium — tree mental model, not flat step count |
| Tree depth | **3 layers** main; **4** for boss/long arcs |
| Branching | **B hub merge** + **C funnel climax** |
| Dice density | **B–C** (~50–70% of non-navigation actions) |
| Failure routing | **Lenient** — no `failure_next_step_id` → fall back to `default_next_step_id`, then `success_next_step_id` (matches `game/[adventureId]/page.tsx`) |
| Combat model | **D** — `EnemyTemplate` + `CombatEncounter`; step triggers via `combat_encounter_id` |
| Combat in playbook | **Full now** — author encounters even before engine exists |
| Defeat | **Hard death** — `defeat_next_step_id` → terminal step (`actions: []`) |
| Output format | **JSON** with 4 top-level keys (see below) |
| Stat gates | **Absolute floor** (`stats: { dexterity: 14 }` = min 14) |
| Items | **Skip** — no `requirements.items` until inventory ships |

---

## Reference: Current dnd-sol Types

Source: `dnd_sol/src/models/types.ts`, mocks: `dnd_sol/src/assets/mocks/adventures.ts`.

### Existing (ship today)

```ts
interface Adventure {
  id: string;
  title: string;
  description: string;
  image?: string;
  level: number;
  first_step_id: string;
}

interface DiceRollParams {
  sides: number;
  rolls: number;
  success_floor: number;
  bonus?: number;
}

interface GameAction {
  id: string;
  title: string;
  description: string;
  success_next_step_id?: string;
  failure_next_step_id?: string;
  default_next_step_id?: string;
  requirements?: {
    stats?: Partial<CharacterStats>;
    items?: string[];  // skip in authored content for now
  };
  dice_roll_params?: DiceRollParams;
}

interface AdventureStep {
  id: string;
  adventureId: string;
  title: string;
  description: string;
  image?: string;
  actions: GameAction[];
  is_winning_step?: bool;
  is_death_step?: bool;
}
```

### Proposed (combat — add to dnd-sol + playbook)

```ts
interface EnemyTemplate {
  id: string;
  name: string;
  race: string;           // CharacterRace enum or string
  class?: string;       // CharacterClass enum or string
  hp: number;
  max_hp: number;
  damage: number;       // simplified per-hit damage
  initiative_bonus?: number;
  srd_ref?: string;     // e.g. "goblin" — baseline from SRD lookup
}

interface CombatEncounter {
  id: string;
  adventure_id: string;
  enemies: { template_id: string; count: number }[];
  initiative: "player" | "enemies" | "situation";
  allow_flee: boolean;
  flee_dc?: number;
  victory_next_step_id: string;
  defeat_next_step_id: string;   // hard death → terminal step
  flee_next_step_id?: string;
}

// Extend AdventureStep:
interface AdventureStep {
  // ...existing
  combat_encounter_id?: string;  // engine enters combat mode; ignores actions while fighting
}
```

### Runtime notes (dnd-sol gaps)

| Gap | Location | Playbook stance |
|-----|----------|-----------------|
| No combat engine | — | Author `CombatEncounter` + `EnemyTemplate`; mark `_meta.engine_status: "pending"` |
| No inventory | `game.service.ts` TODO | Do not author `requirements.items` |
| Player HP on-chain | `dnd_sol` program | Enemy HP static in templates; player HP from character account |
| Dice sides | `game/[adventureId]/page.tsx` | Only supported `sides` values (check `isSupportedDiceSides`) |
| Step routing | `page.tsx` `handleDiceContinue` | Document lenient failure fallback chain |

---

## JSON Output Contract

Single file per adventure (recommended). Top-level shape:

```json
{
  "adventures": [ { "id": "adv_shadow_keep", "...": "..." } ],
  "gameSteps": {
    "step_shadow_keep_entrance": { "id": "...", "actions": [], "...": "..." }
  },
  "enemyTemplates": {
    "enemy_keep_guard": { "id": "...", "hp": 12, "...": "..." }
  },
  "combatEncounters": {
    "enc_shadow_keep_guards": { "id": "...", "victory_next_step_id": "...", "...": "..." }
  },
  "_meta": {
    "format_version": "1.0",
    "party_size": 1,
    "inventory_enforced": false,
    "combat_engine": "pending"
  }
}
```

Maps 1:1 to today's TS exports:

```ts
export const mockAdventures: Adventure[] = ...
export const mockGameSteps: Record<string, AdventureStep> = ...
export const mockEnemyTemplates: Record<string, EnemyTemplate> = ...
export const mockCombatEncounters: Record<string, CombatEncounter> = ...
```

---

## ID Naming Convention

| Entity | Pattern | Example |
|--------|---------|---------|
| Adventure | `adv_{slug}` | `adv_shadow_keep` |
| Step | `step_{advSlug}_{scene}` | `step_shadow_keep_entrance` |
| Action | `action_{scene}_{verb}` | `action_entrance_bell` |
| Enemy template | `enemy_{name}` | `enemy_keep_guard` |
| Combat encounter | `enc_{advSlug}_{name}` | `enc_shadow_keep_guards` |
| Terminal step | `step_{advSlug}_end_{outcome}` | `step_shadow_keep_end_death` |

---

## Adventure Tree Shape

### Layer model (depth 3 default)

```
L0  hook           first_step_id
L1  approach       2–3 actions (different paths)
L2  hub / twist    paths merge (B) or shared complication
L3  funnel climax  (C) — few actions, higher stakes
L4  endings        actions: [] (optional extra layer for epilogue)
```

### Hub merge (B)

Multiple L1 paths reconverge at 1–2 shared L2 steps. Use **variant steps** when state differs (alarm vs quiet), not one generic step.

```
entrance → bell path ──┐
         → sneak path ─┼→ courtyard_quiet | courtyard_alarm (L2 hub variants)
         → around path ─┘
```

### Funnel climax (C)

Before endings, narrow to 1 shared climax step with 2–3 actions, then 2–3 terminal endings.

### Node budget

| Depth | Unique steps (with merge) |
|-------|---------------------------|
| 3 | ~8–18 |
| 4 | ~12–25 |

Every non-terminal step: **2–3 actions**. Every step: **≥1 action with no stat requirement**.

---

## Dice Authoring Rules

- Use on risky/uncertain actions (~50–70%).
- Skip on: backtrack, pure navigation, hub transitions with guaranteed outcome.
- `sides: 20`, `rolls: 1` default; `rolls: 2` for desperate combat narrative (pre-encounter).
- `success_floor`: 8–12 easy, 12–15 standard, 15–18 hard, 16+ expert branch.
- **Lenient failure:** prefer explicit `failure_next_step_id`; if omitted, engine uses `default_next_step_id`.
- Critical success/failure handled by dice engine (`diceOutcomes.ts`).

---

## Combat Authoring Rules

1. SRD lookup enemy baseline: `./scripts/srd-lookup.sh monster <name>`.
2. Simplify to solo balance: single `damage` number, round-based engine TBD.
3. Trigger fight: set `combat_encounter_id` on `AdventureStep` (or action that transitions to combat step).
4. Always wire:
   - `victory_next_step_id` → story continues
   - `defeat_next_step_id` → **terminal** step (`actions: []`, hard death)
   - `flee_next_step_id` if `allow_flee: true`
5. Do **not** model combat rounds as `AdventureStep` chains.

---

## SRD Integration (dungeon-master skill)

Unchanged pipeline for mechanical content:

1. `./scripts/srd-lookup.sh monster <name>` before enemy stats
2. Label homebrew if lookup fails
3. [ATTRIBUTION.md](../ATTRIBUTION.md) in design notes if SRD entities used

Solo JSON output is **simplified** vs full 5e stat blocks — SRD is reference, not paste target.

---

## Build Phases

### Phase 1 — ai-toolbox (this repo)

- [ ] Create `playbooks/dnd-sol-scenario-playbook.md` (authoring workflow + validation checklist)
- [ ] Add JSON schema appendix (or `playbooks/dnd-sol-scenario-schema.json`)
- [ ] Update `SKILL.md` — route dnd-sol requests to new playbook
- [ ] Add example fixture: `playbooks/examples/dnd-sol-shadow-keep.json` (minimal complete sample)
- [ ] Cross-link from `playbooks/authoring-workflow.md`

### Phase 2 — dnd-sol types

- [ ] Add `EnemyTemplate`, `CombatEncounter` to `src/models/types.ts`
- [ ] Add `combat_encounter_id?` to `AdventureStep`
- [ ] Add `health` / `max_health` to frontend `Character` type (align with on-chain)

### Phase 3 — dnd-sol data layer

- [ ] JSON loader or split mock files under `src/assets/mocks/adventures/`
- [ ] API routes serve `enemyTemplates` + `combatEncounters`
- [ ] Validate graph integrity (orphan step IDs, missing terminals)

### Phase 4 — dnd-sol combat engine

- [ ] Combat state machine (round loop, HP, initiative)
- [ ] `combat_encounter_id` entry / exit hooks
- [ ] On-chain HP updates on damage / death
- [ ] Flee resolution vs `flee_dc`

### Phase 5 — polish

- [ ] Inventory + `requirements.items` enforcement
- [ ] Failure malus on dice fail (HP loss) per types.ts TODO
- [ ] CI: JSON schema validation on committed adventures

---

## Validation Checklist (for authored JSON)

```
- [ ] Exactly 1 adventure in `adventures[]` (solo module)
- [ ] `first_step_id` exists in `gameSteps`
- [ ] Every `*_next_step_id` references existing step
- [ ] No orphan steps (reachable from first_step_id)
- [ ] At least 2 terminal steps (`actions: []`) — win + death minimum
- [ ] Every non-terminal step has 2–3 actions
- [ ] Every step has ≥1 action without `requirements.stats`
- [ ] No `requirements.items` (until Phase 5)
- [ ] Dice actions use supported `sides` only
- [ ] Every `combat_encounter_id` exists in `combatEncounters`
- [ ] Every encounter `template_id` exists in `enemyTemplates`
- [ ] Every `defeat_next_step_id` points to terminal step
- [ ] SRD lookups done for referenced monsters; `srd_ref` set
- [ ] `_meta.party_size` = 1
```

---

## Open Questions (defer)

- Import path: one JSON per adventure vs monolithic `adventures.ts`
- Whether hub variants share step ID with action flags or stay separate step nodes (recommend **separate nodes** — matches current engine)
- Critical hit damage multiplier in combat engine
- XP / level-up hooks after adventure complete

---

## Files to Create (Phase 1)

| File | Purpose |
|------|---------|
| `playbooks/dnd-sol-scenario-playbook.md` | Full authoring playbook |
| `playbooks/dnd-sol-scenario-schema.json` | Machine-readable validation |
| `playbooks/examples/dnd-sol-minimal.json` | Smallest valid example |
| `SKILL.md` (edit) | Route table entry |

---

*Plan derived from grill-me session 2025-06-17. Implement Phase 1 when ready.*
