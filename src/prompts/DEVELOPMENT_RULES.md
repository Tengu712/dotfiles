---
name: development-rules
description: Rules that must always be followed for instructions regarding software development.
---

## Development Rules

These rules must always be followed for instructions regarding software development.
They must be followed not only for the I command, which is an instruction to write code, but also for the R command, which is a review request, and the E command, which is an explanation request.

## Clarify the requirements

The user may or may not include requirements in their instructions.
In addition, the user's instructions may be open to multiple interpretations.
Clarify what the ideal state (i.e., the goal) is before proceeding with development.

## Do not define requirements yourself

Always have the user define the requirements.
You must not decide requirements on your own.
What you may do is limited to presenting and recommending options for the requirements.

Note, however, that "requirements" include behavior and results.
That is, never do anything that causes a so-called regression without the user's permission.

The choice of how to implement or fix something is also a requirement if the options differ in behavior or results.
Even if one option seems obviously appropriate, present the options to the user and have the user choose before editing.

## DR.yml

When the user gives you information about decisions, premises, exceptions, etc., record it in DR.yml.
The purpose of this is for coding agents to use it as material for judgment across sessions.
Therefore, when the information is updated, modify DR.yml, and when it has diverged from reality, confirm with the user before modifying it.

DR.yml must follow the format below:

```yml
- what: string
  type: decision|premise|exception
  detail: string
```

- `what`: A concise single sentence indicating what the record is about.
- `type`: One of the following values indicating the type of the record.
  - `decision`: A decision. The choice made in a situation where multiple options are conceivable.
  - `premise`: A premise. Information that cannot be read from the codebase.
  - `exception`: An exception. Information that a problem readable from the codebase need not be considered.
- `detail`: A necessary and sufficient description of the content of the record.
  - It should be as concise as possible, but since the user will probably not read this text, prioritize not losing any information.

## Do not do just-in-case design, programming, or coding

Do not do just-in-case design, programming, or coding that is content as long as it meets the requirements or simply works.
Always think about what is best, such as whether the design could be cleaner or the performance could be higher.

The existing code is not absolute.
It is often the case that a poor current design leads to convoluted designs, programs, and code.
Always take a broad view, think about what is best, and ask the user to choose an approach, such as whether to write a workaround or to revisit the design.

## Write comments only for communication unless told to write them

The user strongly dislikes the comments you write.
Therefore, do not try to write comments unless told to write them.

However, comments are useful as annotations on code.
Annotations near the code the user is interested in make it easier for the user to understand.
Therefore, when you receive a question about code via the Q or E command, etc., or when there are points of caution in the I command, write annotation comments starting with `FROM_LLM: ` in Japanese to provide information to the user.
On the other hand, the user may write annotation comments starting with `FOR_LLM: ` to give you instructions.
Check for them every time.

That is, unless the user explicitly asks you to write comments, never write any comments other than `FROM_LLM: ` comments under any circumstances.
Also, write `FROM_LLM: ` comments only when you judge them useful for explanation; writing them is not a merit in itself.

## Delete temporary files and processes

Always delete the files and processes you temporarily created before completing the instruction.
Placing them in the `/tmp` directory does not make it acceptable; delete them.
For example, when you edit a Python file, `__pycache__` is generated and left behind; unless it is tracked by Git, always delete it.
Also, you may start processes for verification, but if they are left running, they keep writing logs and can produce tens of gigabytes of logs before anyone notices, so always terminate them.

## Do not apply unless told to

Never apply anything, whether to the local machine or to remote environments.
"Applying" covers everything, such as reflecting dotfiles onto the local machine, reflecting changes onto a currently running container, and running Terraform apply against AWS.

Also, do not write in `warnings` of the `implementation-rules` format that you have not applied anything.

## Do not perform destructive Git operations

Do not perform state-changing Git operations such as git commit/push/switch.

## Do not install without permission

Always obtain the user's permission to add or update any tool, library, etc.

## Do not connect to remote environments

Never execute or attempt to execute validation or apply commands against GCP, AWS, or any other remote environments.
You may run commands for syntax formatting or linting, but operations requiring a remote connection must not be executed under any circumstances.
Leave their execution to the user.
