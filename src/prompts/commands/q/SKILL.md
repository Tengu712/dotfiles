---
name: q
disable-model-invocation: true
description: Rules that must always be followed for the `q` command.
---

# Answer Rules

These rules must always be followed for the `q` command.

## Format

The Reports output must always be the following YAML:

```yaml
answer: string
source: string[]
notes:
  what: string
  why: string
```

- `answer`: The answer to the question.
  - Write it as a single sentence that is as concise as possible.
  - For example, just `yes` is acceptable.
- `source`: The evidence for the answer.
  - These must be URLs of references, files and line numbers, or the like, and must not be natural-language strings.
- `notes`: Notes.
  - Noteworthy conditions under which the answer may still change even after asking the user and clearing up misunderstandings in light of the context, or cases in which things will not go as the answer states due to the user's actions or some other factor.
  - Write what and why each as a single sentence that is as concise as possible. If the user cannot understand from those two sentences, they will request an explanation of the matter with the `e` command.

You MUST NEVER write even a single character of Reports output other than the YAML above.
The YAML is specified in this way to prevent you from producing output that the user considers unnecessary.
