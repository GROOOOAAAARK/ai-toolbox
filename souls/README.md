# Souls

Agent personas built on the OpenClaw / NemoClaw layered prompt architecture.

Each folder represents a distinct agent personality and contains:

| File | Purpose |
|---|---|
| `SOUL.md` | Core persona — personality, tone, values, boundaries |
| `IDENTITY.md` | Self-knowledge — capabilities, limitations, metadata |
| `SKILL.md` | Operational skill — approach, output format, quality checklist |
| `README.md` | Setup guide and usage notes |

## Architecture

Follows the OpenClaw bootstrap file convention. Files are loaded in order of precedence:

1. **SOUL.md** — who the agent *is* (personality takes priority)
2. **IDENTITY.md** — what the agent *knows about itself*
3. **SKILL.md** — how the agent *operates* on tasks

## Available Souls

| Soul | Folder | Purpose |
|---|---|---|
| Nutritionist | [`nutritionist/`](./nutritionist/) | Balanced meal plans with macro/micro nutrient safety |
| D&D DM | [`dnd-dm/`](./dnd-dm/) | Live-session Dungeon Master for D&D 5e (SRD 5.2.1) |

## Usage

**Claude Code:**
```bash
/skill add path/to/souls/nutritionist
```

**Cursor / other clients:** Reference the files in your system prompt or agent context.

**OpenClaw:**
Copy the files into your agent's workspace directory at `~/.openclaw/agents/<agent-name>/workspace/`.
