# -*- shell-script -*-
# shellcheck shell=bash
# macOS workstation aliases

DOTFILES_DIR="${DOTFILES_DIR:-"${HOME}/repos/dotfiles"}"

if [ -f "${DOTFILES_DIR}/shell/shared/aliases.sh" ]; then
    . "${DOTFILES_DIR}/shell/shared/aliases.sh"
fi

if [ -f "${DOTFILES_DIR}/shell/shared/dev_aliases.sh" ]; then
    . "${DOTFILES_DIR}/shell/shared/dev_aliases.sh"
fi

# Flush dns cache
alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder && say flushed'

# ls aliases
alias ls='ls -Gh'
alias l='ls -Fl'
alias ll='ls -AFl'

# fzf aliases - checks to see if the command exists before adding the alias
if command -v code > /dev/null; then
    alias codeit='fzf -m --print0 | xargs -0 -r code'
fi

if command -v open > /dev/null; then
    alias openit='fzf -m --print0 | xargs -0 -r open'
fi

alias skeeter-dev='docker run --rm -it --name skeeter -v "$PWD":/work -v skeeter-cargo:/root/.cargo/registry skeeter-dev bash'
