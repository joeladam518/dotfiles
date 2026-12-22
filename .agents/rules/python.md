---
trigger: glob
description: "Conventions for the dotfiles Python CLI."
globs: "**/python/**, **/bin/dotfiles"
paths:
  - "python/**"
  - "bin/dotfiles"
---

# Python CLI

- **Commands are plain functions**: `def cmd_x(args: Namespace) -> None`, attached with argparse's
  `set_defaults(handler=cmd_x)`. No base classes.
- **Keep a command's parser code directly above its handler**, in the command's own module: `_configure_parser(p)`, then
  `add_parser(subparsers)`, then `cmd_x(args)`. `main.py:_build_parser()` registers it.
- Raise `ValidationError` for bad input. `main.py:cli()` prints it and exits with 1.
- Reuse the helpers: `run.py` (subprocesses), `console.py` (prompts and color), `osinfo.py` (OS detection), `paths.py`
  (home paths) and `utils.py`.
- Run `pylint python/dotfiles/` after a change.

To add a command, use the `add-cli-command` skill.
