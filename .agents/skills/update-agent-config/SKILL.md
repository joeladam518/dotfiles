---
name: update-agent-config
description: Add, edit or reorganize the AI agent instructions, rules or skills so they work in Google Antigravity, OpenAI Codex and Claude Code. Use when changing AGENTS.md, CLAUDE.md, or anything under .agents/ or .claude/.
---

# Update agent config

## What each tool reads

| | Antigravity | Codex | Claude Code |
|---|---|---|---|
| `AGENTS.md` | Yes | Yes | Through `CLAUDE.md` |
| `.agents/rules/` | Yes, using `trigger` and `globs` | **No**, only through the list in `AGENTS.md` | Through `.claude/rules`, using `paths` |
| `.agents/skills/` | Yes | Yes | Through `.claude/skills` |

## Where to put it

- **Every task must respect it**: `AGENTS.md`, in a line or two
- **Always or never do something in one part of the repo**: a rule
- **Steps for one kind of task**: a skill

## Rules

Keep them directly in `.agents/rules/`, not in subfolders. Use both sets of headers:

```yaml
---
trigger: glob
description: "One line on what this covers."
globs: "**/some/folder/**, **/file.sh"
paths:
  - "some/folder/**"
  - "file.sh"
---
```

- `globs` is one quoted, comma-separated string. Start each pattern with `**/`, and don't use `{a,b}` groups.
- `paths` and `globs` must cover the same files.
- For a rule that always applies, use `trigger: always_on` and leave out `globs` and `paths`.

## Skills

- One folder each: `.agents/skills/<name>/SKILL.md`. The folder and `name` must match.
- The header has only `name` and `description`. The description decides whether an agent loads the skill, so say what it
  covers and when to use it.

## Finish

1. Update the lists in `AGENTS.md`.
2. Run the check:

   ```shell
   ruby .agents/skills/update-agent-config/scripts/check.rb
   ```
