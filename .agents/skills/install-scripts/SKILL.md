---
name: install-scripts
description: How install.sh and uninstall.sh work, and how to test them without touching the real home folder. Use when running, changing or debugging either script, environment detection, or which config files get linked.
---

# Install and uninstall

```shell
./install.sh [--bash|--zsh] [-e {linux|mac|server}]
./uninstall.sh [--bash|--zsh] [-e {linux|mac|server}]
```

On a new machine, `install.sh` clones the repo to `~/repos/dotfiles` first:

```shell
bash <(curl -fsSL https://raw.githubusercontent.com/joeladam518/dotfiles/master/install.sh) [options]
```

## What they do

- **Shell**: bash by default. `--zsh` works for `linux` and `mac`, not `server`.
- **Environment**: `uname` finds a Mac. Linux is `linux` if X or Wayland desktop sessions are installed, otherwise
  `server`. Don't use `systemctl get-default`: servers can report `graphical.target` with no desktop.
- **Every environment** gets symlinks for the rc file, `.vim`, `.vimrc` and `.tmux.conf`.
- **`linux` and `mac`** also get lazygit and bat symlinks, and a **copy** of `.gitconfig`. Later changes to
  `git/.gitconfig` don't reach machines that are already set up.
- **Existing rc files**: a real file is moved to `.bashrc.old` or `.zshrc.old`. Install stops if that backup already
  exists. A symlink to somewhere else is replaced.
- **Uninstall** removes shell, vim, tmux, lazygit and bat links only if they point into the dotfiles. It never restores
  a `.old` file over one that exists.

## Test safely

**Never test against the real home folder.** Use a throwaway one:

```shell
repo="$(git rev-parse --show-toplevel)"
test_home="$(mktemp -d)"
mkdir "$test_home/repos"
ln -s "$repo" "$test_home/repos/dotfiles"

for script in install.sh uninstall.sh; do
    env -u XDG_CONFIG_HOME -u XDG_CACHE_HOME -u BAT_CONFIG_DIR -u BAT_CACHE_PATH \
        HOME="$test_home" bash "$repo/$script" -e server
    ls -lA "$test_home"
done
```

- Cover the combinations: `server` with bash, and `linux` and `mac` with both bash and zsh.
- Check that every link points to a file that exists.
- For Linux behavior, use an Ubuntu container with the repo mounted read-only.
