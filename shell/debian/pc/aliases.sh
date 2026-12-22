# -*- shell-script -*-
# shellcheck shell=bash
# Linux workstation aliases

DOTFILES_DIR="${DOTFILES_DIR:-"${HOME}/repos/dotfiles"}"

if [ -f "${DOTFILES_DIR}/shell/shared/aliases.sh" ]; then
    . "${DOTFILES_DIR}/shell/shared/aliases.sh"
fi

if [ -f "${DOTFILES_DIR}/shell/shared/debian_aliases.sh" ]; then
    . "${DOTFILES_DIR}/shell/shared/debian_aliases.sh"
fi

if [ -f "${DOTFILES_DIR}/shell/shared/dev_aliases.sh" ]; then
    . "${DOTFILES_DIR}/shell/shared/dev_aliases.sh"
fi

# fzf aliases - checks to see if the command exists before adding the alias
if command -v code > /dev/null; then
    alias codeit='fzf -m --print0 | xargs -0 -r code'
fi

if command -v xdg-open > /dev/null; then
    # xdg-open only takes one file at a time
    alias openit='fzf -m --print0 | xargs -0 -r -n 1 xdg-open'
fi

if command -v subl > /dev/null; then
    alias sublit='fzf -m --print0 | xargs -0 -r subl'
fi

