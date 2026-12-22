#!/usr/bin/env bash

set -Eeo pipefail

DOTFILES_REPO="https://github.com/joeladam518/dotfiles.git"
REPOS_DIR="$(cd "${HOME}/repos" > /dev/null 2>&1 && pwd -P)"
DOTFILES_DIR="${REPOS_DIR}/dotfiles"

# Clone the repo if it doesn't exist (supports running via curl/wget pipe)
if [ ! -d "$DOTFILES_DIR" ]; then
    echo "Cloning dotfiles into ${DOTFILES_DIR}..."
    mkdir -p "${REPOS_DIR}"
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
fi

# Add the bin dir to path if it's not there
if [[ ! "$PATH" =~ (^|:)"$DOTFILES_DIR/bin"(:|$) ]]; then
    export PATH="${PATH}:${DOTFILES_DIR}/bin"
fi

usage() {
    echo "usage: $(basename "${0}") [-h] [--bash|--zsh] [-e {linux|mac|server}]"
    echo ""
    echo "Install dotfiles on to your machine"
    echo ""
    echo "options:"
    echo "  -h, --help                   Display this help message"
    echo "  --bash                       Install bash config (default)"
    echo "  --zsh                        Install zsh config"
    echo "  -e, --env {linux|mac|server} Override environment detection"
    echo ""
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
            # Check if a graphical desktop target is the default (workstation)
            if systemctl get-default 2>/dev/null | grep -q "graphical"; then
                echo "linux"
                return
            fi
            # Fallback: check for installed X/Wayland sessions
            if [ -d "/usr/share/xsessions" ] && [ -n "$(ls /usr/share/xsessions/ 2>/dev/null)" ]; then
                echo "linux"
                return
            fi
            if [ -d "/usr/share/wayland-sessions" ] && [ -n "$(ls /usr/share/wayland-sessions/ 2>/dev/null)" ]; then
                echo "linux"
                return
            fi
            echo "server"
            return
            ;;
        *)
            echo ""
            return
            ;;
    esac
}

# If dest is a regular file (not a symlink), back it up.
# If dest is already a symlink pointing to src, skip.
# If dest is a stale symlink, replace it.
symlink_rc() {
    local src="$1"
    local dest="$2"

    if [ -f "$dest" ] && [ ! -L "$dest" ]; then
        if [ -f "${dest}.old" ]; then
            cmsg -r "Error: ${dest}.old already exists, aborting to avoid data loss" 1>&2
            exit 1
        fi
        mv "$dest" "${dest}.old"
        cmsg -y "Backed up ${dest} → ${dest}.old"
    fi

    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        cmsg -y "Already linked: $(basename "$dest")"
        return
    fi

    # Remove stale symlink (wrong target — e.g. old bashrc/ or zshrc/ path)
    if [ -L "$dest" ]; then
        rm "$dest"
    fi

    ln -s "$src" "$dest"
    cmsg -g "Linked: $(basename "$dest") → $src"
}

# Symlink a config file or folder into place, creating its parent folder.
# Leaves anything already at dest alone.
link_config() {
    local src="$1"
    local dest="$2"

    if [ -L "$dest" ]; then
        cmsg -y "Found an existing $(basename "$dest") symlink at ${dest}"
    elif [ -e "$dest" ]; then
        cmsg -y "Found an existing $(basename "$dest") at ${dest}"
    else
        mkdir -p "$(dirname "$dest")"
        ln -s "$src" "$dest"
        cmsg -g "Linked: ${dest} → ${src}"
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

# Rebuild bat's cache so bat and delta pick up the custom syntaxes and theme.
build_bat_cache() {
    local bat
    bat="$(bat_command)"

    if [ -z "$bat" ]; then
        cmsg -y "bat isn't installed: install it, then run 'bat cache --build' (see docs/install-lazygit.md)"
        return
    fi

    "$bat" cache --build > /dev/null
    cmsg -g "Rebuilt bat's cache with the custom syntaxes and theme"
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
                cmsg -r "Error: --env requires a value {linux|mac|server}" 1>&2
                exit 1
            fi
            env_override="$2"
            shift
            ;;
        -?*)
            cmsg -r "Unknown option: ${1}" 1>&2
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
        cmsg -r "Error: Invalid env '${env_override}'. Must be linux, mac, or server." 1>&2
        exit 1
    fi
    env="$env_override"
else
    env="$(detect_env)"
    if [ -z "$env" ]; then
        cmsg -r "Error: Could not detect environment. Use -e {linux|mac|server} to specify." 1>&2
        exit 1
    fi
    cmsg -c "Detected environment: ${env}"
fi

# Validate combination
if [ "$shell_type" = "zsh" ] && [ "$env" = "server" ]; then
    cmsg -r "Error: zsh is not configured for server. Use --bash or -e {linux|mac}." 1>&2
    exit 1
fi

# Determine rc filename
if [ "$shell_type" = "zsh" ]; then
    rcfile=".zshrc"
elif [ "$env" = "mac" ]; then
    rcfile=".bash_profile"
else
    rcfile=".bashrc"
fi

# Map the environment to its folder under shell/
case "$env" in
    linux)
        shell_dir="debian/pc"
        ;;
    server)
        shell_dir="debian/server"
        ;;
    *)
        shell_dir="$env"
        ;;
esac

rc_src="${DOTFILES_DIR}/shell/${shell_dir}/${rcfile}"

if [ ! -f "$rc_src" ]; then
    cmsg -r "Error: ${rc_src} does not exist"
    exit 1
fi

cd "$HOME" || exit 1

# Remove the other shell's rc symlink if it points into our dotfiles.
# This ensures switching shells (e.g. --bash → --zsh) is a clean swap.
if [ "$shell_type" = "zsh" ]; then
    other_rcfile="$( [ "$env" = "mac" ] && echo ".bash_profile" || echo ".bashrc" )"
else
    other_rcfile=".zshrc"
fi
if [ -L "${HOME}/${other_rcfile}" ] && [[ "$(readlink "${HOME}/${other_rcfile}")" == "${DOTFILES_DIR}/shell/"* ]]; then
    rm "${HOME}/${other_rcfile}"
    cmsg -g "Removed old ${other_rcfile} symlink"
fi

# Link the rc file (replaces stale symlinks from old bashrc/ or zshrc/ paths)
symlink_rc "$rc_src" "${HOME}/${rcfile}"

# Symlink the vimrc files
if [ -L "${HOME}/.vim" ]; then
    cmsg -y "Found an existing .vim directory symlink"
elif [ -d "${HOME}/.vim" ]; then
    cmsg -y "Found an existing .vim directory"
else
    ln -s "${DOTFILES_DIR}/vimrc/.vim" "${HOME}/.vim"
fi
if [ -L "${HOME}/.vimrc" ]; then
    cmsg -y "Found an existing .vimrc symlink"
elif [ -f "${HOME}/.vimrc" ]; then
    cmsg -y "Found an existing .vimrc file"
else
    ln -s "${DOTFILES_DIR}/vimrc/.vimrc" "${HOME}/.vimrc"
fi

# Symlink the tmux config
if [ -L "${HOME}/.tmux.conf" ]; then
    cmsg -y "Found an existing .tmux.conf symlink"
elif [ -f "${HOME}/.tmux.conf" ]; then
    cmsg -y "Found an existing .tmux.conf file"
else
    ln -s "${DOTFILES_DIR}/tmux/.tmux.conf" "${HOME}/.tmux.conf"
fi

# Non-server environments
if [ "$env" != "server" ]; then
    # Copy git config (not for server)
    if [ -L "${HOME}/.gitconfig" ]; then
        cmsg -y "Found an existing .gitconfig symlink"
    elif [ -f "${HOME}/.gitconfig" ]; then
        cmsg -y "Found an existing .gitconfig file"
    else
        cp "${DOTFILES_DIR}/git/.gitconfig" "${HOME}/.gitconfig"
    fi

    # Symlink the lazygit config, and the bat syntaxes and theme delta highlights with
    link_config "${DOTFILES_DIR}/lazygit/config.yml" "$(lazygit_config_dir)/config.yml"
    link_config "${DOTFILES_DIR}/bat/syntaxes" "$(bat_config_dir)/syntaxes"
    link_config "${DOTFILES_DIR}/bat/themes" "$(bat_config_dir)/themes"
    build_bat_cache
fi
