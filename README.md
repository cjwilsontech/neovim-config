# neovim-config

Personal Neovim config. Requires Neovim 0.13+.

## Installation

1. Install language toolchains you use: `node`, `python3`, `go`, `rustup`.
1. Clone to `~/.config/nvim`.
1. Run `./install-osx.sh` or `./install-arch.sh`. This installs system packages, then runs `make bootstrap` to install plugins (pinned by `lazy-lock.json`), treesitter parsers, LSP servers, formatters, debug adapters and test runners.

New to Vim, or rusty? Run `:Tutor`.

## Maintenance

| Command | Purpose |
|---|---|
| `:Lazy update` | Update plugins; writes `lazy-lock.json` |
| `make smoke` | End-to-end check: LSP attach, treesitter, format-on-save, errors, deprecations |
| `:Lazy restore` | Roll plugins back to `lazy-lock.json` if an update broke something |
| `make bootstrap` | Install anything missing (e.g. after pulling on another machine) |

After updating, run `make smoke`; commit `lazy-lock.json` only once it passes.

## Finding keymaps

You don't need to memorize this file:

- Press `<Space>` and wait: which-key shows every leader key, grouped.
- `<leader>?` shows keymaps for the current buffer.
- `<leader>fk` fuzzy-searches every keymap by description.

## Layout

```
lua/cj/
  options.lua    editor settings and <leader>
  keymaps.lua    general keymaps
  autocmds.lua   autocommands
  lazy.lua       plugin manager bootstrap
  plugins/       one file per concern; each returns lazy.nvim specs
scripts/         bootstrap and smoke test
```

Mason tools are declared next to the feature that needs them: each plugin file adds a `mason-tool-installer.nvim` fragment, and the lists are merged.

## Keymap paradigm

`<leader>` is `<Space>`. Custom keys live in mnemonic groups; Neovim's built-in defaults are kept, so upstream docs apply directly.

| Prefix | Group | Examples |
|---|---|---|
| `<leader>f` | **find** | `ff` files, `fg` grep, `fw` word, `fb` buffers, `fr` recent, `fs` symbols, `fd` diagnostics, `fh` help, `fc` config, `fn` notifications, `fR` resume |
| `<leader>c` | **code** | `cf` format, `cd` line diagnostics, `ci`/`co` incoming/outgoing calls, `cs`/`cS` swap argument next/prev |
| `<leader>g` | **git** | `gg` lazygit, `gs` status, `ga` stage hunk, `gr` reset hunk, `gp` preview hunk, `gb` blame line, `gB` blame file, `gd` diff, `gl` log, `gf` file history |
| `<leader>d` | **debug** | `db` breakpoint, `dB` conditional, `dc` start/continue, `dn` step over, `di` into, `do` out, `dr` run to cursor, `dt` terminate, `dv` view, `dw` watch |
| `<leader>r` | **run tests** | `rn` nearest, `rf` file, `ra` all, `rl` last, `rd` debug nearest, `rs` summary, `ro` output, `rw` watch |
| `<leader>q` | **session** | `qs` restore (cwd), `ql` last, `qS` select, `qd` don't save |
| `<leader>t` | **toggle** | `tw` wrap, `ts` spelling, `td` diagnostics, `th` inlay hints, `tc` treesitter context |
| `<leader>m` | **mark** | `m` mark file, `M` marked files menu, `1`–`5` jump to marked file |
| `<leader>e` | explorer | File tree. `nvim .` opens it too. |
| `<leader>u` | undo tree | |
| `<leader>y` | yank to clipboard | `<leader>Y` line; `<leader>p` in visual pastes without losing the register |

`<C-p>` finds git files. `<C-/>` toggles a terminal.

### LSP (Neovim defaults + `gd`/`gD`)

| Key | Action |
|---|---|
| `gd` / `gD` | Definition / declaration |
| `K` | Hover docs |
| `grr` | References |
| `gri` | Implementation |
| `grt` | Type definition |
| `grn` | Rename |
| `gra` | Code action |
| `gO` | Document symbols |
| `<C-s>` (insert) | Signature help |

### Text objects

Combine an operator (`d` delete, `c` change, `y` yank, `v` select) with `a` (around) or `i` (inside) and an object:

| Object | Meaning | Example |
|---|---|---|
| `f` | function | `daf` delete function, `cif` rewrite body |
| `c` | class | `yac` yank class |
| `a` | argument | `dia` delete argument, `cia` change it |
| `l` | loop | `vil` select loop body |
| `h` | git hunk | `vih` select hunk |

### Navigation pairs

`[` / `]` jump backward / forward: `f` function, `c` class (`F`/`C` for the end), `d` diagnostic, `h` git hunk, `q` quickfix, `b` buffer. `]]` / `[[` jump between references to the word under the cursor.

### Completion

`<C-n>` / `<C-p>` select, `<C-y>` accept, `<C-Space>` open, `<C-e>` close.

### Editing essentials

| Key | Action |
|---|---|
| `gcc` / `gc{motion}` | Toggle comment |
| `J` / `K` (visual) | Move selection down / up |
| `zc` / `zo` / `za` | Close / open / toggle fold |
| `<C-o>` / `<C-i>` | Jump back / forward |
| `<C-w>d` | Diagnostic under cursor |

## Language support

| Language | LSP | Format | Debug | Tests |
|---|---|---|---|---|
| Go | gopls | goimports | delve | gotestsum |
| Rust | rust-analyzer (rustup) | rustfmt (LSP) | codelldb | cargo |
| Python | basedpyright, ruff | ruff | debugpy | pytest |
| TS/JS | vtsls, eslint | prettierd | js-debug-adapter | vitest, jest |
| C/C++ | clangd | clang-format | codelldb | |
| Lua | lua_ls | stylua | | |
| Shell | bashls + shellcheck | shfmt | | |
| JSON/YAML | jsonls, yamlls (SchemaStore) | prettierd | | |
| Also | astro, cssls, html, tailwindcss, taplo, dockerls, cmake, markdown_oxide | | | |

`:ConformInfo` shows the formatter for the current buffer; `:checkhealth vim.lsp` shows attached servers.

## Leetcode

`:Leet` opens leetcode.nvim.
