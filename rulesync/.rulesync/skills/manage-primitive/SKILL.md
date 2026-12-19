---
name: manage-primitive
description: Add, edit or remove subagents, skills, commands, rules and hooks in the shared develop rulesync sources, then deploy them to each harness.
targets: ["*"]
---

# Manage primitives in the rulesync sources

The sources live in `rulesync/` of the develop repository, mounted at `~/.config/rulesync` in the container. Edit only the sources under `.rulesync/`, never the generated files in `~/.claude`, `~/.codex`, `~/.kiro` or `~/.agents`.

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

| Type | When to use | Source path |
|------|-------------|-------------|
| **rule** | Always-active rules, coding standards, architecture policies | `.rulesync/rules/<name>.md` |
| **subagent** | Specialized persona with defined role, tools, and delegation rules | `.rulesync/subagents/<name>.md` |
| **skill** | Procedure or knowledge the agent should pick up from context, or that other procedures call | `.rulesync/skills/<name>/SKILL.md` |
| **command** | Task the user starts explicitly by name, especially one with side effects | `.rulesync/commands/<name>.md` |
| **hook** | Event-driven automation triggered before/after agent actions | `.rulesync/hooks.jsonc` |

Choose between skill and command by who starts it:
- Use a **command** when only the user should start it, for example committing, cleaning up resources or updating tools.
- Use a **skill** when the agent should load it on its own when the situation matches, for example logging in when a login page appears.
- Codex marks custom prompts (the command output) as deprecated. They still work at user scope.

## 4. Create or edit files

Confirm the target before deleting files. Full field reference: https://github.com/dyoshikawa/rulesync/blob/main/docs/reference/file-formats.md

### subagent → `.rulesync/subagents/<name>.md`

Tool names differ per harness, so set access in each harness section. Map the same intent to every section:

| Intent | `claudecode` | `kiro` | `codexcli` |
|---|---|---|---|
| Read only | `disallowedTools: ["Edit", "Write", "NotebookEdit"]` | `tools: ["read"]` (+ `shell`, `web` as needed) | `sandbox_mode: read-only` |
| No shell | add `Bash` to `disallowedTools` | omit `shell` | — |
| No sub-agents | add `Agent` to `disallowedTools` | omit `subagent` | — |
| Edit files | omit `disallowedTools` | add `write` | `sandbox_mode: workspace-write` |
| MCP server | allowed unless disallowed | add `@<server>` (for example `@envim-browser`) | allowed |

Kiro gives an agent no tools when `tools` is missing, so always set `kiro.tools`. Kiro selectors: `read`, `write`, `shell`, `web`, `subagent`, `@<server>`, `@<server>/<tool>`, `@mcp`, `@builtin`, `*`.

```markdown
---
name: <name>
targets: ["*"]
description: <role description>
claudecode:
  disallowedTools: ["Edit", "Write", "NotebookEdit"]
kiro:
  tools: ["read", "shell"]
codexcli:
  sandbox_mode: read-only
---

You are the **<Name>**.

<Role definition, rules, and workflow>
```

### skill → `.rulesync/skills/<name>/SKILL.md`

```markdown
---
name: <name>
description: <what this skill does and when to use it>
targets: ["*"]
---

<Procedure or knowledge>
```

Put supporting files (config, data, scripts) in the same directory; they are copied with the skill.

### command → `.rulesync/commands/<name>.md`

```markdown
---
description: <what this command does>
targets: ["*"]
---

<Prompt body. Use $ARGUMENTS for arguments.>
```

Kiro prompt files keep only the body. Put Claude-only fields such as `allowed-tools` under a `claudecode:` section.

### rule → `.rulesync/rules/<name>.md`

```markdown
---
root: true  # true for the always-loaded root rule, false for detail rules
targets: ["*"]
description: <what this rule enforces>
globs: ["**/*"]  # file patterns the rule applies to
---

<Rules and guidelines>
```

Add `rules` to `features` in `rulesync.jsonc` when adding the first rule.

### hook → `.rulesync/hooks.jsonc`

See the hooks section of the field reference. Add `hooks` to `features` in `rulesync.jsonc` when adding the first hook.

## 5. Apply

```bash
cd ~/.config/rulesync && rulesync generate
```

Targets default to `rulesync.jsonc`. To deploy only to the harnesses of this environment, set `targets` in `rulesync.local.jsonc` (not committed).

`delete` is off because the user-scope directories also hold files from other tools. After deleting or renaming a primitive, remove its old generated files by hand:

| Type | Claude | Codex | Kiro |
|---|---|---|---|
| subagent | `~/.claude/agents/<name>.md` | `~/.codex/agents/<name>.toml` | `~/.kiro/agents/<name>.json` |
| skill | `~/.claude/skills/<name>/` | `~/.agents/skills/<name>/` | `~/.kiro/skills/<name>/` |
| command | `~/.claude/commands/<name>.md` | `~/.codex/prompts/<name>.md` | `~/.kiro/prompts/<name>.md` |