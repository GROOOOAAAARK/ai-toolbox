# Brief: <node id> — <intent>

- Repo: <repo>  (one brief per repo)
- Node type: impl | spec
- Deps: <node ids>
- Acceptance ref: <criterion number(s)>
- Scope: <repo-qualified paths you may touch; nothing else>
- Verify: <exact command(s), run in the repo cwd>
- Constraints: <interfaces, style, no new deps, ...>
- Do not: commit, edit the graph or ledgers, touch other repos
- Stop and report if: scope boundary hit, ambiguity, spec/ADR wrong (`spec-drift`), verify fails twice locally
