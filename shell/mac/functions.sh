# -*- shell-script -*-
# shellcheck shell=bash
# macOS workstation functions

DOTFILES_DIR="${DOTFILES_DIR:-"${HOME}/repos/dotfiles"}"

if [ -f "${DOTFILES_DIR}/shell/shared/functions.sh" ]; then
    . "${DOTFILES_DIR}/shell/shared/functions.sh"
fi

if [ -f "${DOTFILES_DIR}/shell/shared/dev_functions.sh" ]; then
    . "${DOTFILES_DIR}/shell/shared/dev_functions.sh"
fi

# Load private or machine-specific settings, which live outside this public repo
if [ -f "${HOME}/.shell_local.sh" ]; then
    . "${HOME}/.shell_local.sh"
fi

