---
trigger: always_on
description: "What must never be committed to this public repo, and how to check before staging."
---

# Public repo

Write every file and commit message as if a stranger is reading it. Removing something later doesn't remove it from the
git history.

## Never commit

- **Secrets**: passwords, tokens, API keys, private keys, `.env` contents
- **Personal info**: email addresses, phone numbers, home addresses, usernames in paths (use `$HOME` or `~`)
- **Private repos**: their names, paths, URLs or contents
- **Work info**: employer, client and project names, internal domains, hostnames, IP addresses, internal tooling

## Instead

- Put machine-specific or private settings in `~/.shell_local.sh`, which is outside the repo. The Mac shell config
  sources it if it exists.
- Use placeholders in examples: `my-project`, `example.com`, `you@example.com`.
- If you're unsure whether something is private, leave it out and ask.

## Before staging or suggesting a commit

1. Read the full `git diff --cached` and check it against this list.
2. Check the staged file list too. Someone else may have staged files since you last looked.

## Exceptions

- Some work references are already in the repo. They aren't a precedent: don't add more or copy them elsewhere.
- **Approved:** `bin/dkr` can stay, including the company and tool names already in it. This covers that file only, and
  doesn't allow adding new work info to it.
