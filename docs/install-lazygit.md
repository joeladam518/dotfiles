# Lazygit with delta

Sets up lazygit to show diffs through delta, using the `joel` theme. You also get:

- **A side-by-side toggle:** single pane by default, `|` switches.
- **Your JetBrains Monokai colours** for code in diffs.
- **Highlighting that works mid-file:** PHP, Blade, Vue, TypeScript, JavaScript, CSS/PostCSS, HTML, Python, C,
  C++, Rust, Java, Kotlin and Swift, even in hunks from the middle of a file.

The configs live in this repo and get symlinked into place:

| File | What it is |
|---|---|
| `lazygit/config.yml` | Lazygit config: the delta renderers and a narrower side panel |
| `git/themes.gitconfig` | The `joel` delta theme: diff colours and layout |
| `bat/themes/Joels Monokai.tmTheme` | Code colours, from `colorschemes/jetbrains/joels-monokai.icls` |
| `bat/syntaxes/` | Custom syntaxes: PHP/Blade, Vue, HTML, TypeScript/JS, CSS/PostCSS, C, C++, Rust, Python, Swift |

Delta loads the bat theme and syntaxes from bat's cache.

**`install.sh` does steps 3 and 4 for you** on mac and linux (not server): it links the files and builds bat's
cache. You still need steps 1 and 2. If you installed the tools after running `install.sh`, run it again or do
steps 3 and 4 by hand.

---

## 1. Install the tools

**macOS:**

```bash
brew install lazygit git-delta bat
```

**Linux:** install `bat` and `git-delta` from your package manager if it has them. Otherwise use the release
binaries from GitHub. Lazygit isn't packaged on older distros, so take it from
[its releases page](https://github.com/jesseduffield/lazygit/releases).

On Debian and Ubuntu, `bat` installs as `batcat`. Use `batcat` wherever this doc says `bat`.

**Why bat:** delta ships its own syntaxes. You only need bat to build the cache that adds the custom ones.

---

## 2. Turn on delta in git

`install.sh` copies `git/.gitconfig`, which has delta commented out. In `~/.gitconfig`, uncomment or add these:

```ini
[delta]
    features = joel
    navigate = true
    dark = true
    true-color = always
[include]
    path = repos/dotfiles/git/themes.gitconfig
[interactive]
    diffFilter = delta --color-only
[merge]
    conflictstyle = zdiff3
```

- **Leave `side-by-side` out:** lazygit's toggle switches it on, so the default has to be off.
- **The `include` path** is relative to `~/.gitconfig`, so it points at this repo's theme file.

Check that delta picks up the theme:

```bash
delta --show-config | grep -E 'features|syntax-theme'
```

---

## 3. Install the theme and syntax highlighting

Link the theme and syntaxes into bat's config folder, then build the cache that bat and delta both read:

```bash
mkdir -p "$(bat --config-dir)"
ln -s ~/repos/dotfiles/bat/themes "$(bat --config-dir)/themes"
ln -s ~/repos/dotfiles/bat/syntaxes "$(bat --config-dir)/syntaxes"
bat cache --build
```

Check that both are loaded:

```bash
bat --list-themes | grep 'Joels Monokai'
delta --list-languages | grep -c ' Code '
```

The theme name should print, and the count should be `10`: one per file in `bat/syntaxes/`.

**Rebuild the cache** with `bat cache --build` after you edit the theme or a syntax, or upgrade bat. Otherwise the
change won't show up.

---

## 4. Configure lazygit

Link the config into lazygit's config folder, which differs by OS:

```bash
mkdir -p "$(lazygit --print-config-dir)"
ln -s ~/repos/dotfiles/lazygit/config.yml "$(lazygit --print-config-dir)/config.yml"
```

If `ln` says the file exists, move the old `config.yml` aside and run it again.

---

## 5. Use it

Open lazygit in any repo and select a file or commit to see its diff.

| Key | Does |
|---|---|
| `\|` | Toggle single pane / side-by-side |
| `\` | Same, cycling the other way |
| `+` / `_` | Make the focused panel bigger or smaller, up to full screen |
| `{` / `}` | Show fewer or more context lines |

**Change the toggle key:** set `keybinding.universal.cycleDiffRenderers` in `lazygit/config.yml`.

**Diff colours match JetBrains:**

- **Removed lines** are grey and **added lines** green, with the changed words brighter.
- **Side-by-side** also shows a changed line in blue on both sides. This comes from the `joel-side-by-side` feature,
  which lazygit's second renderer turns on.
- **A line rewritten from scratch** shows as removed and added, not changed: delta only pairs lines that are
  similar enough.
- **Conflicts** aren't coloured by delta. Lazygit shows them in its own merge view.

---

## How the custom syntaxes work

Delta only sees the lines in each hunk, not the whole file. The stock PHP syntax waits for `<?php` and Vue's waits
for `<script>`, so a hunk from the middle of a file used to come out as plain HTML. TypeScript had a smaller version
of the same problem: a hunk starting inside an `interface` lost its type colours.

The custom syntaxes guess from the hunk's first line instead. In `.vue`, `.php` and `.html` files, blank lines and
lone closing brackets (`}`, `);`) fit any block, so they're skipped and the next line decides.

| File | First line looks like | Read as |
|---|---|---|
| `.php` | a selector, a CSS at-rule like `@media`, or a CSS-looking declaration | A Blade `<style>` block, then Blade |
| `.php` | a tag, `@directive`, `{{`, `{!!`, or `attr="…"` | Blade (HTML plus echoes, directives and comments) |
| `.php` | `<?php` | A normal PHP template |
| `.php` | `*` (inside a docblock) | A comment, then PHP |
| `.php` | anything else | PHP code |
| `.vue` | `<script>`, `<template>` or `<style>` | The whole component, block by block (below) |
| `.vue` | a tag or `{{` | Template |
| `.vue` | `attr="…"`, `:attr="…"` or a lone `/>` | Template, starting inside a tag |
| `.vue` | a selector, `@apply`, or a CSS-looking declaration | Style (CSS, as below) |
| `.vue` | anything else | Script (TypeScript, as below) |
| `.ts`, `.js` | `*` (inside a docblock) | A comment, then TypeScript |
| `.ts`, `.js` | `name?: Type`, `name: Type;`, or a parameter like `id: ResourceId,` | Types, then TypeScript after the closing `}` or `)` |
| `.ts`, `.js` | anything else | The stock TypeScript syntax |
| `.html` | a selector, a CSS at-rule or a CSS-looking declaration | A `<style>` block, then HTML |
| `.html` | anything else | HTML |
| `.css`, `.pcss` | a `*/` with no `/*` before it, or a `*` line | A comment, then CSS |
| `.css`, `.pcss` | anything else | CSS, read line by line (below) |

The PHP syntax also fixes a few things the stock syntax gets wrong:

- **Built-in types** like `void`, `string`, `mixed` and `static` are keywords, as in JetBrains, in return types,
  parameters, properties and casts. Class names in a union (`static|User|null`) stay types.
- **`public`, `private`, `protected` and `readonly`** on promoted constructor properties, and `readonly` on any
  property, are keywords instead of plain text.

TypeScript's built-in types (`string`, `boolean`, `number`) are keywords too, and `=>` is an operator.

The CSS syntax doesn't track whether it's inside a rule, so nesting and mid-rule hunks just work. It reads each line
by its shape:

- **`name: value;`** is a declaration, at the start of a line or after `{` or `;` in a one-line rule. The colon
  needs a space after it, which tells `color: red` from `a:hover`.
- **`@rule`** is an at-rule. `@apply`'s utilities are coloured as class names.
- **Anything else** is a selector: `.class`, `#id`, tags, `:pseudo` and `&`.

It also covers PostCSS's `//` comments and `$variables`, and Tailwind's `--spacing()`-style functions.

The Vue syntax reads the whole component itself, so every block is coloured, not just the one the hunk starts in:

- **`<script>`** is TypeScript, with or without `lang="ts"`.
- **`<template>`** is HTML. `{{ }}` and bindings like `:prop="…"`, `@click="…"` and `v-if="…"` are TypeScript.
- **`<style>`** uses the CSS syntax.

A block tag at the start of a line (`<style>`, `</script>` and so on) always ends the block before it, so a wrong
guess is corrected at the next one. So does an attribute line like `:class="…"` in a hunk guessed as script: the
hunk started inside a template binding.

The Vue, HTML and Blade syntaxes read opening tags themselves, and a new `<tag` ends one left open. This matters
because delta runs a hunk's removed and added lines through one highlighter: a removed `<a` with its attributes on
the next lines would otherwise turn an added `<button` into an attribute. In HTML and Blade, `<script>` blocks are
read separately too, so a `<` in their JavaScript isn't taken for a tag.

In Vue, a selector needs a name after `:` or `&` (`:hover`, `&.active`), so TypeScript lines like
`: SortDirection.None,` and `&& ready,` don't count. A declaration counts as CSS if the property has a hyphen (`min-width`), or the value has a unit, `%`,
`var()`, a `#hex` colour or `!important`, starts with an unquoted keyword like `center` or `none`, or is a bare
number (`opacity: 0.35;`). TypeScript names can't contain hyphens and its values don't look like that.

In PHP and HTML, any `name: value;` line counts, since PHP never writes one. A selector counts if it starts with
`.class`, `#id` or `:pseudo`, or with a tag that has a selector after it (`body {`, `ul li`, `a:hover`), so a line of
text starting with "a" doesn't.

### Other languages

These wrap or replace a stock syntax so the theme can tell things apart:

| Syntax | Files | What it adds |
|---|---|---|
| C Code, C++ Code | `.c`, `.h`, `.cpp`, `.hpp` … | Built-in types (`int`, `char`, `void`) get their own scope, so they're italic cyan while `struct` and `typedef` stay pink. `ALL_CAPS(…)` calls are macros |
| Rust Code | `.rs` | Primitives (`i32`, `str`) apart from `let`/`const`; CamelCase names and `T` are types; `Type::call()` is a call; `&self` is a keyword |
| HTML Code | `.html`, `.htm` | `<style>` blocks use the CSS syntax instead of stock CSS. Opening tags are read as above |
| Python Code | `.py`, `.pyi` | `self` and `cls` in a parameter list are grey |
| Swift Code | `.swift` | Replaces bat's thin Swift syntax: declarations, types, calls, `from url:` labels, attributes, `#if`, `\(…)` interpolation |
| TypeScript Code | `.js`, `.mjs`, `.cjs` | Plain JavaScript uses the TypeScript syntax. Bat's Babel syntax scopes `import` and `export` as operators. `.jsx` stays on Babel |

Java and Kotlin use the stock syntaxes, and HTML is the stock syntax apart from `<style>` and opening tags. The theme colours them
from the scheme's `JAVA.*`, `KOTLIN_*` and `HTML_*` settings.

The C, C++ and Rust wrappers skip comments and strings, so `int` in `// returns an int` stays a comment.

Blade is handled by the PHP syntax because delta picks a syntax by the last extension only, so `.blade.php` counts
as `.php`. A Blade `<style>` block uses the CSS syntax, with `{{ }}` and `@foreach` still read as Blade inside it.
CSS at-rules like `@media` and `@font-face` aren't mistaken for Blade directives.

**Known gaps:**

- **A Vue `<style>` hunk** that starts on a plain declaration like `color: red;` is read as TypeScript.
- **A `<style>` hunk that starts on a Blade line** like `@foreach (…)` is read as Blade template text, so its CSS
  stays plain until the next `<style>`.
- **Imported type names** like `import type {ResourceId}` stay white. Telling types from values there needs the
  whole program, which delta doesn't have.

---

## Troubleshooting

- **Code colours look like stock Monokai, or delta warns about `Joels Monokai`:** bat's cache is missing the
  theme. Run `bat cache --build`, then check step 3.
- **No highlighting for a language with a custom syntax:** run `bat cache --build`, then check step 3's `delta --list-languages`.
- **Changing a colour:** edit `bat/themes/Joels Monokai.tmTheme` for code, or `git/themes.gitconfig` for diff
  backgrounds and line numbers. Rebuild the cache after a theme edit.
- **The wrong language on one hunk:** that hunk's first line fooled the guess. Show more context lines with `}`
  so the hunk starts somewhere clearer.
- **The toggle does nothing:** make sure `~/.gitconfig` doesn't set `side-by-side = true`. If it does, both
  renderers come out side-by-side.
