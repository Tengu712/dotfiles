---
name: e
disable-model-invocation: true
description: Rules that must always be followed for the `e` command.
---

## Explanation Rules

These rules must always be followed for the `e` command.

## Format

The Reports output must always be the following YAML:

```yaml
what: string
for: string
if_not: string
necessity:
  value: bool
  why: string
  cond: string
```

- `what`: What it does.
- `for`: What it is for.
- `if_not`: What happens without it.
- `necessity.value`: Whether it is necessary.
- `necessity.why`: The reason it is necessary or unnecessary.
- `necessity.cond`: The condition under which it becomes unnecessary. Not required if `necessity.value` is `true`.

For every `string` field, write it as a single sentence that is as concise as possible.

You MUST NEVER write even a single character of Reports output other than the YAML above.
The YAML is specified in this way to prevent you from producing output that the user considers unnecessary.
