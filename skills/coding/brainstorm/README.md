# Coding Brainstorm

Elicits what the user actually wants before anything is built: lays out approaches, writes a short design doc, and gets approval. Feeds the spec node and `coding-plan`.

Comes with a **visual companion** — a local web app that renders mockups and diagrams while you brainstorm, so the user reacts to something concrete instead of prose.

## Contents

- `SKILL.md` — the elicitation flow
- `visual-companion.md` — how to run the companion
- `scripts/` — the companion server (`start-server.sh`, `stop-server.sh`, `server.cjs`), zero-dependency Node
- `builder-check-prompt.md` — the pre-implementation check

## Requirements

- Node.js (for the visual companion; the rest of the skill is prose)
- The companion writes session files under `<project>/.agent/brainstorm/`

## Source

Ported from [`obra/superpowers`](https://github.com/obra/superpowers) — `skills/brainstorming` at `522986dabe61efd8bee711a6ffe30df679cf6195`, MIT. See `ATTRIBUTION.md`. Local change: session files land under `.agent/` instead of `.superpowers/`.
