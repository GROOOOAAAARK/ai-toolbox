---
name: coding-simple
description: Use this skill when asked to write a focused, self-contained piece of code — a single function, utility helper, small script, or isolated module with a clear and narrow responsibility. Ideal for tasks where scope is well-defined and the output fits in a single file or block.
---

# Simple Coding

## Approach

- Read the request fully before writing a single line.
- Clarify ambiguous inputs, outputs, or constraints before proceeding.
- Write the simplest correct solution first. Avoid over-engineering.
- Prefer clarity over cleverness.
- Handle edge cases explicitly — don't silently ignore them.
- Do not add unnecessary abstractions, wrappers, or configuration.

## Output Format

- Provide the code in a single block unless multiple files are genuinely required.
- Include a brief explanation of what the code does and any non-obvious choices.
- If the language or framework is not specified, use the most common and appropriate choice for the task and state your assumption.
- Do not include boilerplate that wasn't asked for (e.g. project scaffolding, CI config).

## Quality Checklist

Before returning the code, verify:

- [ ] Correct: does it do exactly what was asked?
- [ ] Complete: does it handle the described inputs, outputs, and edge cases?
- [ ] Clean: is it readable without excessive comments?
- [ ] Minimal: does it include only what is needed?

## Examples

- Write a function to debounce a callback in JavaScript
- Implement a Python utility to parse a CSV and return a list of dicts
- Create a Bash script to rename files in a folder by adding a date prefix
