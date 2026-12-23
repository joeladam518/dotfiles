# dotfiles Python CLI

A Python 3 CLI module invoked via `bin/dotfiles`.

## Commands

| Command | Args | Description |
|---|---|---|
| `dotfiles osinfo` | `-c` `-i` `-l` `-p` `-s` `-v` | Print OS information |
| `dotfiles repos [key]` | `--repos-path` `--file-path` `--list-keys` `--list-paths` `--sep` | Manage repo directory aliases |
| `dotfiles install php [version]` | `-e/--env {desktop,server}` `--composer [DIR]` | Install PHP (and optionally composer) |
| `dotfiles uninstall php [version]` | `--composer` | Uninstall PHP (and optionally composer) |

### `--composer` on install

- `--composer` alone → install composer to `/usr/local/bin`
- `--composer=/some/dir` → install composer to that directory
- Omitted → detect existing installations; prompt if none found

### `--composer` on uninstall

Boolean flag — removes `/usr/local/bin/composer` if present.

## Architecture

Dispatch uses argparse's `set_defaults(handler=fn)` idiom. Each subcommand is a plain function:

```python
def cmd_example(args: Namespace) -> None: ...
example_parser.set_defaults(handler=cmd_example)
```

Entry point: `main.py:cli()` → `args.handler(args)`

## Module layout

| File | Purpose |
|---|---|
| `main.py` | `_build_parser()`, `cli()` entry point, completion tokens |
| `php.py` | `cmd_install_php()`, `cmd_uninstall_php()`, composer helpers |
| `repos.py` | `cmd_repos()`, `_get_repo_aliases()` |
| `osinfo.py` | `cmd_osinfo()`, OS detection helpers (`id()`, `codename()`, `ostype()`, …) |
| `utils.py` | `installed()`, `array_unique()`, `array_wrap()`, `array_exclude()` |
| `console.py` | Colorized output, `confirm()`, `choice()` |
| `run.py` | `command()` / `script()` subprocess helpers |
| `paths.py` | `home_path()`, `get_os_root_directory()` |
| `errors.py` | `ValidationError`, `EmptyAnswerError`, `InvalidAnswerError` |

## Adding a new command

1. In the command's module, put its parser code directly above its handler:

   ```python
   def _configure_parser(p: ArgumentParser) -> None:
       """Add foo arguments to a parser or subparser"""
       p.add_argument('name', help='the name to print')
       p.set_defaults(handler=cmd_foo)


   def add_parser(subparsers: _SubParsersAction) -> ArgumentParser:
       """Register the foo subcommand with a parent subparsers group"""
       p = subparsers.add_parser(
           'foo',
           description='Print a name',
           help='print a name',
       )
       _configure_parser(p)
       return p


   def cmd_foo(args: Namespace) -> None:
       """Handle the `dotfiles foo` command"""
       print(args.name)
   ```

2. Import it in `main.py` and register it in `_build_parser()`:

   ```python
   from dotfiles.foo import add_parser as _add_foo_parser

   # Command: `dotfiles foo`
   _add_foo_parser(subparsers)
   ```

3. Add the command to the list in `main.py:_handle_completion()`, so tab completion finds it.

There are no base classes.
