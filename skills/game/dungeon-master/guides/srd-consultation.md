# SRD Consultation Rules

Mandatory workflow when this skill cites D&D 5e SRD mechanics.

## Golden Rules

1. **Lookup before cite** — run `./scripts/srd-lookup.sh` for every SRD stat, spell, item, condition, or rule term.
2. **Never invent SRD stats** — if lookup fails, state that; offer homebrew or ask user.
3. **One excerpt per lookup** — never load entire `spells.md` or `monsters-A-Z.md` into context.
4. **Default reference** — `dnd-srd-5.2.1` unless user specifies another registered ref.
5. **Attribution** — append [ATTRIBUTION.md](../ATTRIBUTION.md) block when delivering scenarios using SRD content.

## When Unsure Where to Look

Read [srd-file-map.md](srd-file-map.md) first, then run the appropriate lookup.

## Workflow

```
Need mechanical fact?
  → Identify type (monster, spell, item, rule, …)
  → Run: ./scripts/srd-lookup.sh [--ref ID] <type> <name>
  → Use excerpt in scenario; note source in GM notes
  → If miss: srd-search.sh "<keywords>" OR homebrew block
```

## Examples

```bash
./scripts/srd-lookup.sh monster goblin
./scripts/srd-lookup.sh spell fireball
./scripts/srd-lookup.sh condition poisoned
./scripts/srd-lookup.sh item "potion of healing"
./scripts/srd-search.sh "long rest"
```

## Design Questions (Not Entity Lookups)

For encounter difficulty, action economy, travel rules:

```bash
./scripts/srd-search.sh "encounter building"
./scripts/srd-lookup.sh rule advantage
```

Prefer search + targeted rule lookup over general knowledge.

## Homebrew

See [homebrew-policy.md](homebrew-policy.md). Never present homebrew as SRD; never fake a lookup citation.

## Corpus Missing

If `reference/dnd-srd-5.2.1/` empty:

```bash
git submodule update --init --recursive
./scripts/build-index.sh
```

Do not proceed with invented stats until corpus is available.
