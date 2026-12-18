# neovim-config

Personal Neovim config. Requires Neovim 0.12+.

## Installation

1. Clone to `~/.config/nvim`.
1. Install system dependencies: `./install-osx.sh` or `./install-arch.sh`.
1. Launch `nvim`. lazy.nvim installs plugins, Mason installs LSP servers and formatters, and nvim-treesitter compiles parsers.

New to Vim, or rusty? Run `:Tutor`.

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
```

## Keymap paradigm

`<leader>` is `<Space>`. Custom keys live in mnemonic groups; Neovim's built-in defaults are kept, so upstream docs apply directly.

| Prefix | Group | Examples |
|---|---|---|
| `<leader>f` | **find** | `ff` files, `fg` grep, `fw` word, `fb` buffers, `fr` recent, `fs` symbols, `fd` diagnostics, `fh` help, `fc` config, `fR` resume |
| `<leader>c` | **code** | `cf` format, `cd` line diagnostics, `ci`/`co` incoming/outgoing calls |
| `<leader>g` | **git** | `gs` status, `ga` stage hunk, `gr` reset hunk, `gp` preview hunk, `gb` blame line, `gB` blame file, `gd` diff, `gl` log |
| `<leader>t` | **toggle** | `tw` wrap, `ts` spelling, `td` diagnostics, `th` inlay hints, `tc` treesitter context |
| `<leader>m` | **mark** | `m` mark file, `M` marked files menu, `1`–`5` jump to marked file |
| `<leader>e` | explorer | File tree. `nvim .` opens it too. |
| `<leader>u` | undo tree | |
| `<leader>y` | yank to clipboard | `<leader>Y` line; `<leader>p` in visual pastes without losing the register |

`<C-p>` finds git files.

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

### Navigation pairs

`[` / `]` jump backward / forward: `d` diagnostic, `h` git hunk, `q` quickfix, `b` buffer.

### Completion

`<C-n>` / `<C-p>` select, `<C-y>` accept, `<C-Space>` open, `<C-e>` close.

### Editing essentials

| Key | Action |
|---|---|
| `gcc` / `gc{motion}` | Toggle comment |
| `J` / `K` (visual) | Move selection down / up |
| `ih` | "Inside hunk" text object, e.g. `vih` |
| `zc` / `zo` / `za` | Close / open / toggle fold |
| `<C-o>` / `<C-i>` | Jump back / forward |
| `<C-w>d` | Diagnostic under cursor |

## Formatting

Files format on save via conform.nvim, falling back to the LSP formatter. `:ConformInfo` shows what applies to the current buffer.

## Leetcode

`:Leet` opens leetcode.nvim.
