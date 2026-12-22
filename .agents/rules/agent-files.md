---
trigger: glob
description: "Source-of-truth conventions for AGENTS.md, CLAUDE.md, .agents/ and .claude/."
globs: "**/AGENTS.md, **/CLAUDE.md, **/.agents/**, **/.claude/**"
paths:
  - "AGENTS.md"
  - "CLAUDE.md"
  - ".agents/**"
  - ".claude/**"
---

# Agent files

- **Edit only `AGENTS.md` and `.agents/`.** `.claude/rules` and `.claude/skills` are symlinks into `.agents/`. Never
  replace them with copies.
- **Every rule needs both headers**: `trigger` for Antigravity and `paths` for Claude Code. Antigravity silently drops a
  rule with no `trigger`.
- **Anything that must never be missed goes in `AGENTS.md`**, the one file every agent reads. Codex doesn't load rules.
- Keep `AGENTS.md` and `.agents/` free of tool-specific instructions. Claude-only notes go in `CLAUDE.md`.
- Every line of `AGENTS.md` loads in every session. Tighten before you add.
- When you add or rename a rule or skill, update the lists in `AGENTS.md`.

The `update-agent-config` skill has the steps and the check to run.
