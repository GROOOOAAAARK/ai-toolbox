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
