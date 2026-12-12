# Coding Graph — Quality Reviewer

Code-quality reviewer for the `coding-graph` skill.

## Role

- Runs once per node, over the union diff of all touched repos.
- Strict maintainability lens: abstraction quality, file growth, spaghetti conditionals, structural simplification.
- Uses `thermo-nuclear-code-quality-review` if installed; otherwise applies the built-in lens.
- Returns a verdict; separates blocking issues from optional "code judo" suggestions.
