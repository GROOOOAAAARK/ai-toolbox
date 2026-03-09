# AI Toolbox

A curated collection of MCP server configurations and AI skills to help developers and AI users improve AI capabilities, productivity, and output quality.

## Contents

| Section | Path | Purpose |
|---|---|---|
| MCP Configs | [`mcp/`](./mcp/) | Ready-to-use MCP server config templates for popular tools |
| Skills | [`skills/`](./skills/) | LLM-agnostic skill files that improve AI performance on specific tasks |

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
