---
name: manage-primitive
description: Add, edit or remove instructions, agents, skills and hooks in the shared develop APM package.
---

# Manage primitives in the APM package

## 1. Determine operation

Ask the user what they want to do:
- **Add**: Create a new primitive
- **Edit**: Modify an existing primitive
- **Delete**: Remove an existing primitive

If editing or deleting, identify the target file by listing existing primitives or asking the user.

## 2. Gather requirements

Ask the user:
- **Name**: identifier for the primitive (kebab-case)
- **Purpose**: what it should do / what to change

## 3. Determine type

Choose the appropriate primitive type based on the use case:

| Type | When to use | Deploy path |
|------|-------------|-------------|
| **instruction** | Always-active rules, coding standards, architecture policies | `.apm/instructions/<name>.md` |
| **agent** | Specialized persona with defined role, tools, and delegation rules | `.apm/agents/<name>.agent.md` |
| **skill** | Reusable procedures invoked by name or selected by context | `.apm/skills/<name>/SKILL.md` |
| **hook** | Event-driven automation triggered before/after agent actions | `.apm/hooks/<name>.json` |

Use a skill for shared tasks, including explicitly invoked commands. APM does not deploy prompts to Codex.

## 4. Create or edit files

Edit `apm/` in the develop repository, mounted at `~/.config/apm` in the container. Confirm the target before deleting files.

### instruction → `.apm/instructions/<name>.md`

```markdown
---
name: <name>
description: <what this instruction enforces>
inclusion: always  # or fileMatch with globs
---

<Rules and guidelines in markdown>
```

### agent → `.apm/agents/<name>.agent.md`

```markdown
---
name: <name>
description: <role description>
---

You are the **<Name>**.

<Role definition, rules, and workflow>
```

### skill → `.apm/skills/<name>/SKILL.md`

```markdown
---
name: <name>
description: <what this skill does>
license: MIT
---

## What I do

<Detailed explanation>

## When to use me

<Trigger conditions>

## Important Instructions

<Step-by-step procedure>
```

Plus any supporting files (config, data) in the same directory.

### hook → `.apm/hooks/<name>.json`

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "hooks": [
          {"type": "command", "command": "<shell command>", "timeout": 10}
        ]
      }
    ]
  }
}
```

Supported events: `PreToolUse`, `PostToolUse`, `PreInvocation`, `PostInvocation`, `Stop`.

## 5. Apply

```bash
apm install -g --target kiro,codex,claude ~/.config/apm && apm compile -g
```
