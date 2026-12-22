#!/usr/bin/env bash

set -Eeo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" >/dev/null 2>&1 && pwd -P)"

usage() {
    echo "usage: $(basename "${0}") [-h] [--bash|--zsh] [-e {linux|mac|server}]"
    echo ""
    echo "Uninstall dotfiles from your machine"
    echo ""
    echo "options:"
    echo "  -h, --help                   Display this help message"
    echo "  --bash                       Uninstall bash config (default)"
    echo "  --zsh                        Uninstall zsh config"
    echo "  -e, --env {linux|mac|server} Override environment detection"
}

is_valid_env() {
    echo "linux mac server" | grep -w -q "$1"
}

detect_env() {
    local os
    os="$(uname -s)"

    case "$os" in
        Darwin)
            echo "mac"
            return
            ;;
        Linux)
            # Keep in step with detect_env in install.sh
            if [ -d "/usr/share/xsessions" ] && [ -n "$(ls /usr/share/xsessions/ 2>/dev/null)" ]; then
                echo "linux"
                return
            fi
            if [ -d "/usr/share/wayland-sessions" ] && [ -n "$(ls /usr/share/wayland-sessions/ 2>/dev/null)" ]; then
                echo "linux"
                return
            fi
            echo "server"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Remove dest only if it's a symlink into this repo, so anything else is left alone.
unlink_config() {
    local dest="$1"

    local repos_dir target

    if [ ! -L "$dest" ]; then
        return 0
    fi

    target="$(readlink "$dest")"
    # install.sh resolves symlinks in ~/repos before linking, so match that path too
    repos_dir="$(cd "${HOME}/repos" > /dev/null 2>&1 && pwd -P || true)"

    if [[ "$target" == "${DOTFILES_DIR}/"* ]] ||
        [[ "$target" == "${HOME}/repos/dotfiles/"* ]] ||
        [[ -n "$repos_dir" && "$target" == "${repos_dir}/dotfiles/"* ]]; then
        rm -v "$dest"
    else
        echo "Left alone: ${dest} → ${target} (not a dotfiles link)"
    fi
}

# Print the bat command, which Debian and Ubuntu install as batcat.
# Prints nothing when bat isn't installed.
bat_command() {
    if command -v bat > /dev/null 2>&1; then
        echo "bat"
    elif command -v batcat > /dev/null 2>&1; then
        echo "batcat"
    fi
}

# Print the folder bat reads its config from.
bat_config_dir() {
    local bat
    bat="$(bat_command)"

    if [ -n "$bat" ]; then
        "$bat" --config-dir
    else
        echo "${XDG_CONFIG_HOME:-${HOME}/.config}/bat"
    fi
}

# Print the folder lazygit reads its config from, which differs between macOS and Linux.
lazygit_config_dir() {
    if command -v lazygit > /dev/null 2>&1; then
        lazygit --print-config-dir
    elif [ "$(uname -s)" = "Darwin" ]; then
        echo "${HOME}/Library/Application Support/lazygit"
    else
        echo "${XDG_CONFIG_HOME:-${HOME}/.config}/lazygit"
    fi
}

# Parse options
shell_type="bash"
env_override=""

while :; do
    case "${1-}" in
        -h | --help)
            usage
            exit 0
            ;;
        --bash)
            shell_type="bash"
            ;;
        --zsh)
            shell_type="zsh"
            ;;
        -e | --env)
            if [ -z "${2-}" ]; then
                echo "Error: --env requires a value {linux|mac|server}" 1>&2
                exit 1
            fi
            env_override="$2"
            shift
            ;;
        -?*)
            echo "Unknown option: ${1}" 1>&2
            exit 1
            ;;
        *)
            break
            ;;
    esac
    shift
done

# Determine environment
if [ -n "$env_override" ]; then
    if ! is_valid_env "$env_override"; then
        echo "Error: Invalid env '${env_override}'. Must be linux, mac, or server." 1>&2
        exit 1
    fi
    env="$env_override"
else
    env="$(detect_env)"
    if [ -z "$env" ]; then
        echo "Error: Could not detect environment. Use -e {linux|mac|server} to specify." 1>&2
        exit 1
    fi
    echo "Detected environment: ${env}"
fi

# Determine rc filename
if [ "$shell_type" = "zsh" ]; then
    rcfile=".zshrc"
elif [ "$env" = "mac" ]; then
    rcfile=".bash_profile"
else
    rcfile=".bashrc"
fi

cd "$HOME" || exit 1

# Remove the rc symlink
unlink_config "${HOME}/${rcfile}"

# Restore the backup, but never over an rc file that's still there
if [ -f "${HOME}/${rcfile}.old" ]; then
    if [ -e "${HOME}/${rcfile}" ] || [ -L "${HOME}/${rcfile}" ]; then
        echo "Kept ${rcfile}: not restoring ${rcfile}.old over it"
    else
        mv "${HOME}/${rcfile}.old" "${HOME}/${rcfile}"
        echo "Restored ${rcfile}.old → ${rcfile}"
    fi
fi

unlink_config "${HOME}/.vim"
unlink_config "${HOME}/.vimrc"
unlink_config "${HOME}/.tmux.conf"

if [ "$env" = "server" ]; then
    exit 0
fi

if [ -L "${HOME}/.gitconfig" ]; then
    rm -iv "${HOME}/.gitconfig"
fi

# Remove the lazygit config and bat links, then rebuild bat's cache without the custom syntaxes and theme
unlink_config "$(lazygit_config_dir)/config.yml"
unlink_config "$(bat_config_dir)/syntaxes"
unlink_config "$(bat_config_dir)/themes"
bat="$(bat_command)"
if [ -n "$bat" ]; then
    "$bat" cache --build > /dev/null
    echo "Rebuilt bat's cache"
fi
