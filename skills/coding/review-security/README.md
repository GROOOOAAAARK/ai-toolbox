# Coding Graph — Security Reviewer

Security reviewer for the `coding-graph` skill.

## Role

- Runs once per node, over the union diff of all touched repos.
- Checks trust boundaries (including repo-to-repo calls), input validation, secrets, authorization, injection, destructive operations, and new dependencies.
- May be skipped when the node touches no sensitive surface.
- Returns a verdict with severity; blockers cite `<repo>:file:line` and the required fix.
