# nvix

A modular, reproducible Neovim configuration built with
[Nixvim](https://github.com/nix-community/nixvim) and
[flake-parts](https://flake.parts/).

Run a configured editor directly, install it through Home Manager, or
reuse selected modules in an existing Nixvim configuration.

---

## Three variants

| Variant | Use case | Includes |
|---------|----------|----------|
| `bare` | Quick edits and code review | Git tools, LazyGit, and syntax highlighting for 33 grammars |
| `core` | Software development (default) | Git tools, completion, LSP, session management, Markdown preview, full grammar set and image support |
| `full` | Everything | core + LaTeX (vimtex, texlab, texpresso) |

## Quick start

With Nix and flakes enabled, open a file without installing nvix:

```bash
nix run github:semi710/nvix#core -- README.md
```

Replace `core` with `bare` or `full` to try another variant. Press `Esc`,
type `:q` and press Enter to quit an unchanged buffer. See the
[keymaps](keymaps.md) for shortcuts. The default leader key is Space.

See [Variants](variants.md) for what's in each, [Usage](usage.md) for full
integration, and [Customization](customization.md) for extending and
overriding.

## Docs

Docs are served at [nvix.semi.sh](https://nvix.semi.sh). To preview locally:

```bash
just doc
```
