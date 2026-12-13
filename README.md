# AI Toolbox

A curated collection of MCP server configurations and AI skills to help developers and AI users improve AI capabilities, productivity, and output quality.

## Contents

| Section | Path | Purpose |
|---|---|---|
| MCP Configs | [`mcp/`](./mcp/) | Ready-to-use MCP server config templates for popular tools |
| Skills | [`skills/`](./skills/) | LLM-agnostic skill files that improve AI performance on specific tasks |
| Souls | [`souls/`](./souls/) | Full agent personas with personality, identity, and operational skills |

---

## MCP Configurations

Each tool gets its own folder with a setup guide and a config template using `{{PLACEHOLDER}}` syntax for credentials.

Compatible with: **Claude Desktop**, **Claude Code**, **Cursor**, **OpenCode**, and any client using the standard `mcpServers` format.

### How to use an MCP config

```bash
# 1. Navigate to the tool folder
cd mcp/github

# 2. Read the setup guide
cat README.md

# 3. Copy the template and fill in your credentials
cp config.template.json config.json
# edit config.json — replace all {{PLACEHOLDER}} values

# 4. Merge the mcpServers block into your AI client's config file
```

---

## Skills

Skills follow the [Agent Skills standard](https://agentskills.io) — each skill is a folder containing a `SKILL.md` file with YAML frontmatter and instructions. Skills are LLM-agnostic and platform-agnostic.

Compatible with: **Claude Code**, **Claude.ai**, **Cursor**, and any platform supporting the Agent Skills format.

### Global

> [`skills/global/`](./skills/global/)

| Skill | Folder | Purpose |
|---|---|---|
| Caveman | [`skills/global/caveman/`](./skills/global/caveman/) | Ultra-compressed communication mode — cuts ~75% token usage while keeping full technical accuracy |
| Grill Me | [`skills/global/grill-me/`](./skills/global/grill-me/) | Stress-test a plan or design through relentless interviewing |

### Coding

> [`skills/coding/`](./skills/coding/)

| Skill | Folder | Purpose |
|---|---|---|
| Review Guide | [`skills/coding/review-guide/`](./skills/coding/review-guide/) | Generate a structured PR/MR review guide with diagrams and optimal review order |
| Commit Emoji Message | [`skills/coding/commit-emoji-message/`](./skills/coding/commit-emoji-message/) | Generate atomic commit messages with emojis selected from the zig-commit-emoji CLI |
| Commit Conventional | [`skills/coding/commit-conventional/`](./skills/coding/commit-conventional/) | Generate conventional commit messages following the Conventional Commits 1.0 specification |
| Atomic Commits | [`skills/coding/atomic-commits/`](./skills/coding/atomic-commits/) | Enforce one-concern-per-commit splits when the user requests atomic commits |
| Concise PR | [`skills/coding/concise-pr/`](./skills/coding/concise-pr/) | Write short PR/MR descriptions and open the PR using the repo's template, with honest testing checkboxes |
| Coding Graph | [`skills/coding/graph/`](./skills/coding/graph/) | Run coding work as a graph of nodes with gates across multiple repos and subagents |
| Coding Graph Implement | [`skills/coding/graph-implement/`](./skills/coding/graph-implement/) | Implementation subagent role for the coding graph |
| Coding Graph Review: Spec | [`skills/coding/graph-review-spec/`](./skills/coding/graph-review-spec/) | Spec reviewer for the coding graph |
| Coding Graph Review: Security | [`skills/coding/graph-review-security/`](./skills/coding/graph-review-security/) | Security reviewer for the coding graph |
| Coding Graph Review: Quality | [`skills/coding/graph-review-quality/`](./skills/coding/graph-review-quality/) | Code-quality reviewer for the coding graph |

## Souls

Agent personas built on the OpenClaw / NemoClaw layered prompt architecture. Each soul is a folder containing a `SOUL.md` (persona), `IDENTITY.md` (capabilities), and `SKILL.md` (operational workflow).

Compatible with: **Claude Code**, **Claude.ai**, **Cursor**, **OpenClaw**, and any platform supporting system prompt injection.

> [`souls/`](./souls/)

| Soul | Folder | Purpose |
|---|---|---|
| Nutritionist | [`souls/nutritionist/`](./souls/nutritionist/) | Balanced meal plans with macro/micro nutrient safety |

---

## Contributing

1. **New MCP**: create a folder under `mcp/`, add a `README.md` and a `config.template.json`.
2. **New skill**: create a folder under the relevant capability in `skills/`, add a `SKILL.md` (with YAML frontmatter) and a `README.md`.
3. **New soul**: create a folder under `souls/`, add a `SOUL.md`, `IDENTITY.md`, `SKILL.md`, and `README.md`.
4. Never commit `config.json` files — they contain secrets.
