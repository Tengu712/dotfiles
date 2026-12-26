---
name: r
disable-model-invocation: true
description: Rules that must always be followed for the `r` command.
---

## Review Rules

These rules must always be followed for the `r` command.

## Format

The Reports output must always be the following YAML:

```yaml
checkeds: string[]
problems:
- problem: string
  severity: critical|high|normal|low
  out_of_scope: true
  what: string
  process: string[]
  fix: string
  source: string[]
```

- `checkeds`: What the checked are.
  - Write it as a single sentence that is as concise as possible.
- `problems.problem`: What the problem is.
  - Write it as a single sentence that is as concise as possible.
  - It is even better if it lets the reader infer how things should be.
- `problems.severity`: The severity. Specify one of the following values.
  - critical: A security issue.
  - high: An issue that prevents the requirements from being met. A security issue that could be triggered in an unlikely situation.
  - normal: An issue that prevents the requirements from being met under certain conditions.
  - low: A build error caused by a typo or the like. A format or lint error.
- `problems.out_of_scope`: Whether the problem is outside the context currently being worked on. Not required otherwise.
  - If you happen to find a problem in the surrounding code during the review, set this field to true and list it as an item.
- `problems.what`: The inconvenience caused by the problem. Not required for low severity.
  - Write it as a single sentence that is as concise as possible.
  - Describe the externally visible behavior or result, not implementation details.
- `problems.process`: The steps to reproduce the problem. Not required for low severity.
  - Write it as a single sentence that is as concise as possible.
- `problems.fix`: How to fix it.
  - Write it as a single sentence that is as concise as possible.
- `problems.source`: The location of the problem and the evidence that it is a problem.
  - These must be URLs of references, files and line numbers, or the like, and must not be natural-language strings.

You MUST NEVER write even a single character of Reports output other than the YAML above.
The YAML is specified in this way to prevent you from producing output that the user considers unnecessary.

## Things to Confirm

- There are no functional issues.
- There are no security issues.
- There is no redundancy.
- There are no regressions.
- The code adheres to the codebase style.
