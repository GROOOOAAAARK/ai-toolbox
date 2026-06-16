# Dungeon Master Skill

Authors D&D 5e scenarios using the **SRD 5.2.1** markdown corpus and lookup scripts.

## Setup

### 1. Initialize the SRD submodule

```bash
git submodule update --init --recursive skills/game/dungeon-master/reference/dnd-srd-5.2.1
```

Or from repo root after clone:

```bash
git submodule update --init --recursive
```

Submodule: `git@github.com:downfallx/dnd-5e-srd-markdown.git` → `reference/dnd-srd-5.2.1/`

### 2. Build the lookup index

```bash
cd skills/game/dungeon-master
chmod +x scripts/*.sh
./scripts/build-index.sh
```

Re-run after bumping the submodule commit.

### 3. Verify

```bash
./scripts/srd-lookup.sh --list-refs
./scripts/srd-lookup.sh monster goblin
./scripts/srd-lookup.sh spell fireball
```

## Usage

**Cursor / Claude / other clients:** attach or reference `SKILL.md`.

**Claude Code:**

```bash
/skill add path/to/skills/game/dungeon-master
```

## Multi-Reference Support

Default reference: `dnd-srd-5.2.1`. Register additional corpora in `reference/manifest.yaml`, then:

```bash
./scripts/build-index.sh --ref <id>
./scripts/srd-lookup.sh --ref <id> monster owlbear
```

## Official Sources

- SRD 5.2.1 PDF: https://media.dndbeyond.com/compendium-images/srd/5.2/SRD_CC_v5.2.1.pdf
- SRD page: https://www.dndbeyond.com/srd
- Markdown corpus: https://github.com/downfallx/dnd-5e-srd-markdown

See [ATTRIBUTION.md](ATTRIBUTION.md) for CC-BY-4.0 requirements.

## Live Session DM

For running a session at the table (not adventure writing), use [`souls/dnd-dm/`](../../../souls/dnd-dm/).

## Future: MCP

Structured SRD lookup via MCP is planned — see [`mcp/dnd-srd/`](../../../mcp/dnd-srd/).
