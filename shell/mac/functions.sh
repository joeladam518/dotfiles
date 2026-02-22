# -*- shell-script -*-
# shellcheck shell=bash
# macOS workstation functions

DOTFILES_DIR="${DOTFILES_DIR:-"${HOME}/repos/dotfiles"}"

if [ -f "${DOTFILES_DIR}/shell/functions.sh" ]; then
    . "${DOTFILES_DIR}/shell/functions.sh"
fi

if [ -f "${DOTFILES_DIR}/shell/dev_functions.sh" ]; then
    . "${DOTFILES_DIR}/shell/dev_functions.sh"
fi


