# AGENTS.md

Personal dotfiles: shell configs, editor and terminal settings, and utility scripts. Installed with symlinks on three
kinds of system: `linux` (workstation), `mac` and `server`.

## This repo is public

**Never add anything that exposes personal, private or work information.** That covers code, comments, docs, examples,
test data and commit messages. Anything pushed stays in the git history, even if a later commit removes it.

- No secrets, email addresses, usernames in paths, private repo names, or employer, client or project names.
- Read the full `git diff --cached` against `.agents/rules/public-repo.md` before staging or suggesting a commit.
- If you're unsure whether something is private, leave it out and ask.

## Layout

| Path | What's there |
|---|---|
| `install.sh`, `uninstall.sh` | Link and unlink everything, with environment detection |
| `shell/` | Bash and zsh configs: `debian/pc`, `debian/server`, `mac`, and `shared` for all of them |
| `bin/` | Scripts on `$PATH`: `cmsg` (colored messages), `dkr` (Docker helper), `dotfiles` (Python CLI), `transMP4grify` (video conversion) |
| `python/dotfiles/` | The CLI behind `bin/dotfiles` |
| `bash-completion/`, `zsh-completion/` | Custom completions |
| `git/`, `lazygit/`, `bat/` | Git config, plus the delta, lazygit and bat themes and syntaxes |
| `vimrc/`, `tmux/`, `terminals/` | Vim (vim-plug), tmux (`Ctrl+a` prefix) and Alacritty configs |
| `docs/`, `tools/` | Setup guides and one-off setup scripts |

## Checks

There are no automated tests. Run what fits the change:

```shell
bash -n path/to/script.sh    # syntax
shellcheck path/to/script.sh
pylint python/dotfiles/
```

Test the installers only in a throwaway home folder (the `install-scripts` skill).

## Code style

- 4-space indentation, 2 for YAML. UTF-8, LF line endings. `.editorconfig` has the full rules.

## Rules (`.agents/rules/`)

Some tools load these on their own. **If yours doesn't, read the matching rule before you edit.**

| Rule | Read it before |
|---|---|
| `public-repo.md` | Any change |
| `shell.md` | Editing `shell/`, `bin/`, `tools/`, `tmux/`, completions or the installers, or changing the prompt |
| `python.md` | Editing `python/` |
| `agent-files.md` | Editing `AGENTS.md`, `CLAUDE.md`, `.agents/` or `.claude/` |

## Skills (`.agents/skills/`)

- `install-scripts`: run, change or safely test `install.sh` and `uninstall.sh`
- `add-cli-command`: add a command to the `dotfiles` CLI
- `update-agent-config`: add or change rules, skills or these instructions for every agent
