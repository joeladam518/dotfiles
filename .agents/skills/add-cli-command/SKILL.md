---
name: add-cli-command
description: Add, rename or remove a command or subcommand of the `dotfiles` Python CLI in python/dotfiles, including its parser, registration and shell completions. Use for any new `dotfiles <command>`, not for standalone scripts in bin/.
---

# Add a `dotfiles` command

1. **Write the command** in its own module in `python/dotfiles/`, or an existing one that fits. Keep this order:

   ```python
   def _configure_parser(p: ArgumentParser) -> None:
       """Add example arguments to a parser or subparser"""
       p.add_argument('name', help='the name to print')
       p.set_defaults(handler=cmd_example)


   def add_parser(subparsers: _SubParsersAction) -> ArgumentParser:
       """Register the example subcommand with a parent subparsers group"""
       p = subparsers.add_parser(
           'example',
           description='Print a name',
           help='print a name',
       )
       _configure_parser(p)
       return p


   def cmd_example(args: Namespace) -> None:
       """Handle the `dotfiles example` command"""
       print(args.name)
   ```

2. **Register it** in `main.py:_build_parser()`. Import `add_parser` under a private name, like the others:
   `from dotfiles.example import add_parser as _add_example_parser`. For `dotfiles install <thing>` or
   `dotfiles uninstall <thing>`, pass `install_subparsers` or `uninstall_subparsers`.
3. **Add it to completion.** `main.py:_handle_completion()` has a hard-coded list of commands. If the command has its own
   second-level completions, also add a case to `bash-completion/completions/_dotfiles` and
   `zsh-completion/completions/_dotfiles`.
4. **Document it** in `python/dotfiles/README.md`.

## Verify

```shell
bin/dotfiles example --help
bin/dotfiles example test
bin/dotfiles --completion
pylint python/dotfiles/
```
