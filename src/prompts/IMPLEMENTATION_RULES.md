---
name: implementation-rules
description: Rules that must always be followed for the I command.
---

## Implementation Rules

These rules must always be followed for the I command.

## Format

The Reports output must always be the following YAML:

```yaml
changes: string[]
warnings: string[]
check:
  format: bool
  lint: bool
  test: bool
  real: bool
```

- `changes`: The behavior and results changed by the implementation.
  - Describe externally visible changes, such as the program's execution order, output results, or appearance.
  - Conversely, do not describe implementation details such as which files changed and how.
- `warnings`: Points of caution.
  - For example, a report of any problem that occurred during implementation, command execution, verification, etc.
  - For example, a report of any problem found that is unrelated to the current change.
  - For example, points of caution or supplementary notes that are outside the requirements or that the user does not seem to be aware of. For these, ask the user questions before completion to align your understanding, so that you need to write them as little as possible.
- `check.format`: Whether formatting was run and passed. Not required if no format command is defined.
- `check.lint`: Whether linting was run and passed. Not required if no lint command is defined.
- `check.test`: Whether tests were run and passed. Not required if no tests exist.
- `check.real`: Whether you verified that the requirements are met by actually running it, and whether they are met.

For every `string` field, write it as a single sentence that is as concise as possible.

## Design

Strive for the best design.

- Divide domains appropriately.
  - For example, given A-a created by function A and B-b created by function B, a design in which function B saves both A-a and B-b to the DB is dirty.

## Coding Style

Search the codebase extensively for similar examples and imitate the existing coding style.

When writing a function or the like with not a single usage example in the codebase, reconsider whether you truly need to use it.
