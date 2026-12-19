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

| Tool | Folder | What it enables |
|---|---|---|
| Atlassian | [`mcp/atlassian/`](./mcp/atlassian/) | Jira issues, Confluence pages, sprints |
| Blitzit | [`mcp/blitzit/`](./mcp/blitzit/) | Task and session management |
| Docker | [`mcp/docker/`](./mcp/docker/) | Containers, images, volumes, compose |
| GitHub | [`mcp/github/`](./mcp/github/) | Repos, issues, PRs, Actions |
| Google | [`mcp/google/`](./mcp/google/) | Gmail, Drive, Calendar, Sheets |
| Linear | [`mcp/linear/`](./mcp/linear/) | Issues, cycles, projects |
| Postman | [`mcp/postman/`](./mcp/postman/) | Collections, environments, API requests |
| Slack | [`mcp/slack/`](./mcp/slack/) | Channels, messages, threads |
| TradingView | [`mcp/tradingview/`](./mcp/tradingview/) | Chart data, indicators, screener |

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
| Simple Coding | [`skills/coding/simple/`](./skills/coding/simple/) | Write focused, single-responsibility code |
| Complex Coding | [`skills/coding/complex/`](./skills/coding/complex/) | Implement multi-file features with architectural judgment |
| Coding Plan | [`skills/coding/plan/`](./skills/coding/plan/) | Turn a spec into an implementation plan of bite-sized tasks |
| Coding TDD | [`skills/coding/tdd/`](./skills/coding/tdd/) | Write the failing test first, then the minimal code (red-green-refactor) |
| Coding Debug | [`skills/coding/debug/`](./skills/coding/debug/) | Find root cause before proposing any fix |
| Coding Brainstorm | [`skills/coding/brainstorm/`](./skills/coding/brainstorm/) | Elicit what the user actually wants before building |
| Coding Graph | [`skills/coding/graph/`](./skills/coding/graph/) | Run a plan as a graph of nodes with gates across repos and subagents |
| Coding Graph Inline | [`skills/coding/graph-inline/`](./skills/coding/graph-inline/) | Execute a plan inline in one session, sharing the graph workspace |
| Use Worktrees | [`skills/coding/use-worktrees/`](./skills/coding/use-worktrees/) | Ensure an isolated workspace via native tools or a git worktree |
| Review | [`skills/coding/review/`](./skills/coding/review/) | Review code for correctness, security, and quality |
| Review: Spec | [`skills/coding/review-spec/`](./skills/coding/review-spec/) | Spec reviewer for coding-graph |
| Review: Security | [`skills/coding/review-security/`](./skills/coding/review-security/) | Security reviewer for coding-graph |
| Review: Quality Lens | [`skills/coding/review-quality-lens/`](./skills/coding/review-quality-lens/) | Strict maintainability review (thermo-nuclear lens) |
| Planification | [`skills/coding/planification/`](./skills/coding/planification/) | Produce structured technical plans before writing code |
| Code Review | [`skills/coding/review/`](./skills/coding/review/) | Review code for correctness, security, and quality |
| Review Guide | [`skills/coding/review-guide/`](./skills/coding/review-guide/) | Generate a structured PR/MR review guide with diagrams and optimal review order |
| Coding Ship | [`skills/coding/ship/`](./skills/coding/ship/) | Finish a development branch: verify, integrate, clean up |
| Concise PR | [`skills/coding/concise-pr/`](./skills/coding/concise-pr/) | Write short PR/MR descriptions and open the PR using the repo's template |
| Atomic Commits | [`skills/coding/atomic-commits/`](./skills/coding/atomic-commits/) | Enforce one-concern-per-commit splits when the user requests atomic commits |
| Commit Conventional | [`skills/coding/commit-conventional/`](./skills/coding/commit-conventional/) | Write Conventional Commits 1.0 messages |
| Commit Emoji Message | [`skills/coding/commit-emoji-message/`](./skills/coding/commit-emoji-message/) | Generate atomic commit messages with emojis from the zig-commit-emoji CLI |


### Product

> [`skills/product/`](./skills/product/)

| Skill | Folder | Purpose |
|---|---|---|
| QA | [`skills/product/qa/`](./skills/product/qa/) | Write test plans, acceptance criteria, and bug reports |
| Roadmap | [`skills/product/roadmap/`](./skills/product/roadmap/) | Build and prioritize product roadmaps |
| Feature Design | [`skills/product/feature-design/`](./skills/product/feature-design/) | Design features from user needs to full spec |

### Game

> [`skills/game/`](./skills/game/)

| Skill | Folder | Purpose |
|---|---|---|
| Dungeon Master | [`skills/game/dungeon-master/`](./skills/game/dungeon-master/) | Author D&D 5e scenarios and encounters using SRD 5.2.1 lookups |

---

## Souls

Agent personas built on the OpenClaw / NemoClaw layered prompt architecture. Each soul is a folder containing a `SOUL.md` (persona), `IDENTITY.md` (capabilities), and `SKILL.md` (operational workflow).

Compatible with: **Claude Code**, **Claude.ai**, **Cursor**, **OpenClaw**, and any platform supporting system prompt injection.

> [`souls/`](./souls/)

| Soul | Folder | Purpose |
|---|---|---|
| Nutritionist | [`souls/nutritionist/`](./souls/nutritionist/) | Balanced meal plans with macro/micro nutrient safety |
| D&D DM | [`souls/dnd-dm/`](./souls/dnd-dm/) | Live-session Dungeon Master for D&D 5e (SRD 5.2.1) |

---

## Repository Structure

```
ai-toolbox/
├── mcp/                          # MCP server configurations
│   ├── README.md                 # MCP usage guide
│   └── <tool>/
│       ├── README.md             # Setup instructions
│       └── config.template.json  # Config template with placeholders
│
├── skills/                       # AI skills
│   ├── global/
│   │   ├── README.md
│   │   ├── caveman/
│   │   │   ├── README.md
│   │   │   └── SKILL.md
│   │   └── grill-me/
│   │       ├── README.md
│   │       └── SKILL.md
│   ├── coding/
│   │   ├── README.md
│   │   ├── simple/
│   │   │   ├── README.md
│   │   │   └── SKILL.md
│   │   ├── complex/
│   │   │   ├── README.md
│   │   │   └── SKILL.md
│   │   ├── planification/
│   │   │   ├── README.md
│   │   │   └── SKILL.md
│   │   ├── review/
│   │   │   ├── README.md
│   │   │   └── SKILL.md
│   │   ├── review-guide/
│   │   │   ├── README.md
│   │   │   └── SKILL.md
│   │   ├── commit-emoji-message/
│   │   │   ├── README.md
│   │   │   └── SKILL.md
│   │   ├── graph/
│   │   │   ├── README.md
│   │   │   ├── SKILL.md
│   │   │   ├── references/
│   │   │   └── templates/
│   │   ├── graph-implement/
│   │   ├── graph-review-spec/
│   │   ├── graph-review-security/
│   │   └── graph-review-quality/
│   └── product/
│       ├── README.md
│       ├── qa/
│       │   ├── README.md
│       │   └── SKILL.md
│       ├── roadmap/
│       │   ├── README.md
│       │   └── SKILL.md
│       └── feature-design/
│           ├── README.md
│           └── SKILL.md
│   └── game/
│       ├── README.md
│       └── dungeon-master/
│           ├── SKILL.md
│           ├── README.md
│           ├── playbooks/
│           ├── guides/
│           ├── reference/
│           │   ├── manifest.yaml
│           │   └── dnd-srd-5.2.1/    # git submodule
│           ├── index/
│           └── scripts/
│
└── souls/                        # Agent personas (OpenClaw-style)
    ├── README.md                 # Souls usage guide
    └── <agent>/
        ├── README.md             # Setup instructions
        ├── SOUL.md               # Persona, tone, values, boundaries
        ├── IDENTITY.md           # Capabilities and limitations
        └── SKILL.md              # Operational workflow and output format
```

---

## Installer

The CLI is a Zig binary (`ai-toolbox`). Releases publish archives for Linux, macOS, and Windows; install scripts download the matching asset from [GitHub Releases](https://github.com/GROOOOAAAARK/ai-toolbox/releases).

**Linux / macOS** (default install dir: `$HOME/.local/bin`, override with `AI_TOOLBOX_INSTALL_DIR`):

```bash
curl -fsSL https://raw.githubusercontent.com/GROOOOAAAARK/ai-toolbox/trunk/installer/unix.sh | sh
```

Pin a release tag:

```bash
curl -fsSL https://raw.githubusercontent.com/GROOOOAAAARK/ai-toolbox/trunk/installer/unix.sh | sh -s -- v0.1.0
# or
AI_TOOLBOX_VERSION=v0.1.0 curl -fsSL https://raw.githubusercontent.com/GROOOOAAAARK/ai-toolbox/trunk/installer/unix.sh | sh
```

**Windows** (x86_64; default install dir: `%LOCALAPPDATA%\Programs\ai-toolbox\bin`):

```powershell
irm https://raw.githubusercontent.com/GROOOOAAAARK/ai-toolbox/trunk/installer/windows.ps1 | iex
```

Pin a version:

```powershell
$env:AI_TOOLBOX_VERSION = 'v0.1.0'
irm https://raw.githubusercontent.com/GROOOOAAAARK/ai-toolbox/trunk/installer/windows.ps1 | iex
```

Override install dir with `$env:AI_TOOLBOX_INSTALL_DIR`. Set `$env:AI_TOOLBOX_SKIP_PATH = '1'` to skip updating the user `PATH`.

**Build from source** (Zig 0.16+):

```bash
zig build -Doptimize=ReleaseSafe
# zig-out/bin/ai-toolbox
```

Publishing binaries is automated when you push a tag matching `v*` (see [`.github/workflows/release.yml`](.github/workflows/release.yml)).

---

## Contributing

1. **New MCP**: create a folder under `mcp/`, add a `README.md` and a `config.template.json`.
2. **New skill**: create a folder under the relevant capability in `skills/`, add a `SKILL.md` (with YAML frontmatter) and a `README.md`.
3. **New soul**: create a folder under `souls/`, add a `SOUL.md`, `IDENTITY.md`, `SKILL.md`, and `README.md`.
4. Never commit `config.json` files — they contain secrets.
