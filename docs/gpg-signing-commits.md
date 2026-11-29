# GPG Signing for Git Commits and Tags

Set up a GPG key, add it to GitHub, and make git sign every commit and tag. These steps cover Ubuntu/Debian,
Fedora and macOS.

> **Heads up: aliases can't force signing.** Git ignores any alias that has the same name as a built-in command,
> so `commit = commit -S` or `tag = tag -s` does nothing. To sign every time, use the `commit.gpgsign` and
> `tag.gpgSign` settings (step 6).

Reference: [GitHub docs: Managing commit signature verification](https://docs.github.com/en/authentication/managing-commit-signature-verification)

---

## 1. Install GPG

| OS | Command |
|---|---|
| **Ubuntu / Debian** | `sudo apt update && sudo apt install gnupg pinentry-gnome3` |
| **Fedora** | `sudo dnf install gnupg2 pinentry-gnome3` |
| **macOS** | Install [GPG Suite](https://gpgtools.org), or `brew install --cask gpg-suite` |

`pinentry` is the program that asks for your passphrase. On a headless server, use `pinentry-curses` instead of
`pinentry-gnome3`. **No passphrase?** Install it anyway: gpg still uses it to ask during key generation.

**macOS:** GPG Suite comes with everything: `gpg` (linked at `/usr/local/bin/gpg`), a Mac passphrase prompt that can
save to your Keychain, and the GPG Keychain app for managing keys. There's nothing else to configure.

Check that it works:

```bash
gpg --version
```

---

## 2. Generate a key

```bash
gpg --full-generate-key
```

At the prompts:

- **Kind of key**: the default (ECC, `ed25519`) is fine. RSA 4096 also works.
- **Expiration**: your choice. `0` means it never expires. You can extend it later.
- **Name and email**: the email **must match** a verified email on your GitHub account and your git `user.email`.
  Otherwise GitHub shows commits as "Unverified".
- **Passphrase**: use one, and store it in your password manager.
  **No passphrase?** Leave both prompts blank and confirm when gpg warns you. Anyone with a copy of your
  `~/.gnupg` folder can then sign as you.

---

## 3. Find your key ID

```bash
gpg --list-secret-keys --keyid-format=long
```

```
sec   ed25519/3AA5C34371567BD2 2026-01-01 [SC]
      ...
uid                 [ultimate] Your Name <you@example.com>
```

The key ID is the part after the `/`. Here that's `3AA5C34371567BD2`. The examples below use it, so swap in yours.

---

## 4. Add the public key to GitHub

Print the public key:

```bash
gpg --armor --export 3AA5C34371567BD2
```

Then either:

- **In the browser**: go to [github.com/settings/keys](https://github.com/settings/keys), click **New GPG key**, then
  paste the whole block, including the `-----BEGIN PGP PUBLIC KEY BLOCK-----` and `END` lines.
- **With the `gh` CLI**:

  ```bash
  gpg --armor --export 3AA5C34371567BD2 > /tmp/gpg-public.asc
  gh gpg-key add /tmp/gpg-public.asc
  ```

  If `gh` says it lacks permission, run `gh auth refresh -s write:gpg_key` and try again.

---

## 5. Tell git which key to use

```bash
git config --global user.signingkey 3AA5C34371567BD2
```

This writes `signingkey` under `[user]` in `~/.gitconfig`. Also check that `user.email` matches the key's email:

```bash
git config --global user.email
```

---

## 6. Turn on signing in `~/.gitconfig`

`install.sh` copies `git/.gitconfig` to `~/.gitconfig`, and the signing settings in it are **commented out**.
**Uncomment** them in `~/.gitconfig`:

```gitconfig
[user]
    name = Your Name
    email = you@example.com
    signingkey = 3AA5C34371567BD2
[commit]
    gpgsign = true
[tag]
    gpgSign = true
```

What each one does:

- **`commit.gpgsign`**: every commit is signed, including amends, rebases and cherry-picks.
- **`tag.gpgSign`**: every `git tag` is signed. Signed tags are annotated tags, so git asks for a message. Pass
  `-m "message"` to skip the editor.

To sign a single commit or tag without these settings, use `git commit -S` or `git tag -s` (lowercase for tags).

Or set them from the command line:

```bash
git config --global commit.gpgsign true
git config --global tag.gpgSign true
```

---

## 7. Let GPG find your terminal

Without this, the passphrase prompt can fail with `Inappropriate ioctl for device`. Add this to your `~/.bashrc` or
`~/.zshrc`:

```bash
export GPG_TTY="$(tty)"
```

`shell/mac/.bash_profile` already sets it. The Linux and zsh entry points don't set it yet.

**No passphrase?** You can skip this step, since gpg never needs to prompt.

---

## 8. Test it

```bash
# GPG on its own
echo "test" | gpg --clearsign

# A signed commit
git commit --allow-empty -m "test signed commit"
git log --show-signature -1

# A signed tag
git tag test-signed -m "test signed tag"
git tag -v test-signed
git tag -d test-signed
```

Look for `Good signature from "Your Name <you@example.com>"`. After you push, GitHub shows a **Verified** badge on the
commit.

---

## Troubleshooting

**No passphrase?** You can ignore the passphrase-prompt entries below.

**`gpg: signing failed: No secret key`**: `user.signingkey` doesn't match a key in
`gpg --list-secret-keys --keyid-format=long`.

**`gpg failed to sign the data`**: run `echo test | gpg --clearsign` to see the real error. It's usually `GPG_TTY` or
pinentry. Restart the agent with `gpgconf --kill gpg-agent`.

**The passphrase prompt never shows up** (often in GUI apps or IDEs): on Linux, install the pinentry from step 1. On
macOS, check that `which gpg` points to GPG Suite (`/usr/local/bin/gpg`), not a Homebrew `gnupg`.

**The passphrase is never asked for on macOS**: GPG Suite saved it to your Keychain. To reset it, delete the
"GnuPG" entry in Keychain Access.

**GitHub shows "Unverified"**: the key's email isn't a verified email on your GitHub account, or it doesn't match the
commit author's email.

**Key expired**: run `gpg --edit-key 3AA5C34371567BD2`, then `expire`, set a new date, and `save`. Re-upload the
public key to GitHub.

---

## Useful commands

```bash
# List keys
gpg --list-secret-keys --keyid-format=long

# Back up a key (store this somewhere safe)
gpg --export-secret-keys --armor 3AA5C34371567BD2 > my-key-backup.asc

# Add, change or remove a passphrase (leave it blank to remove it)
gpg --change-passphrase 3AA5C34371567BD2

# Import a key on a new machine
gpg --import my-key-backup.asc

# Delete a key (public + secret)
gpg --delete-secret-and-public-key 3AA5C34371567BD2
```
