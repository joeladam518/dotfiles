---
trigger: glob
description: "Conventions for the bash and zsh configs, scripts, completions and installers."
globs: "**/shell/**, **/bin/**, **/tools/**, **/tmux/**, **/bash-completion/**, **/zsh-completion/**, **/install.sh, **/uninstall.sh"
paths:
  - "shell/**"
  - "bin/**"
  - "tools/**"
  - "tmux/**"
  - "bash-completion/**"
  - "zsh-completion/**"
  - "install.sh"
  - "uninstall.sh"
---

# Shell

## Where things go

- **Entry points**: `shell/debian/{pc,server}/.bashrc`, `shell/debian/pc/.zshrc`, `shell/mac/.bash_profile` and
  `shell/mac/.zshrc`. Each sources the `aliases.sh` and `functions.sh` beside it, which source from `shell/shared/`.
- **`shell/shared/`**: `aliases.sh` and `functions.sh` load everywhere, `dev_*` on workstations, and `debian_*` on
  Debian and Ubuntu.
- The environments and folders have different names: `linux` is `shell/debian/pc`, `server` is `shell/debian/server`.

## Rules

- **Files in `shell/shared/` must work in both bash and zsh.** Test both. In zsh, never name a variable `path`: it's
  tied to `$PATH`.
- **macOS has BSD tools and Linux has GNU or Rust ones.** Options differ for `ls`, `sed`, `xargs` and others. Older GNU
  `ls` rejects `--sort=name`, for example.
- Standalone bash scripts start with `set -Eeo pipefail`. Files that get sourced must not set it.
- **Keep the git prompt on `bash-git-prompt`** (`~/.bash-git-prompt/gitprompt.sh`), in zsh too. Don't replace it, or
  suggest replacing it, with `vcs_info`, the oh-my-zsh `git-prompt` plugin or anything else.
- `detect_env` is duplicated in `install.sh` and `uninstall.sh`. Change both together.
