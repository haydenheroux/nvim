# nvim

Neovim configuration. 

## plugins 

| plugin | purpose |
| --- | --- |
| [L3MON4D3/LuaSnip](https://github.com/L3MON4D3/LuaSnip) | snippets |
| [R-nvim/R.nvim](https://github.com/R-nvim/R.nvim) | R integration |
| [ThePrimeagen/harpoon](https://github.com/ThePrimeagen/harpoon) | file navigation (`harpoon2` branch) |
| [VPavliashvili/json-nvim](https://github.com/VPavliashvili/json-nvim) | JSON syntax/conceal |
| [catppuccin/nvim](https://github.com/catppuccin/nvim) | theme |
| [folke/lazy.nvim](https://github.com/folke/lazy.nvim) | plugin manager (bootstrapped) |
| [hrsh7th/cmp-nvim-lsp](https://github.com/hrsh7th/cmp-nvim-lsp) | LSP completion |
| [hrsh7th/nvim-cmp](https://github.com/hrsh7th/nvim-cmp) | completion |
| [kdheepak/cmp-latex-symbols](https://github.com/kdheepak/cmp-latex-symbols) | LaTeX symbol completion |
| [lervag/vimtex](https://github.com/lervag/vimtex) | LaTeX filetype plugin |
| [lewis6991/gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git integration |
| [mhartington/formatter.nvim](https://github.com/mhartington/formatter.nvim) | formatter integration |
| [mfussenegger/nvim-jdtls](https://github.com/mfussenegger/nvim-jdtls) | Java LSP (jdtls) |
| [mfussenegger/nvim-lint](https://github.com/mfussenegger/nvim-lint) | linter integration |
| [micangl/cmp-vimtex](https://github.com/micangl/cmp-vimtex) | LaTeX reference completion |
| [mrcjkb/haskell-tools.nvim](https://github.com/mrcjkb/haskell-tools.nvim) | Haskell tooling |
| [mrcjkb/rustaceanvim](https://github.com/mrcjkb/rustaceanvim) | Rust tooling (rust-analyzer) |
| [neovim/nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP configuration |
| [nvim-lualine/lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | statusline |
| [nvim-telescope/telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | fuzzy finder |
| [nvim-treesitter/nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Tree-sitter parsers/queries (`main` branch) |
| [nvimdev/lspsaga.nvim](https://github.com/nvimdev/lspsaga.nvim) | LSP UI (hover, rename, finder) |
| [onsails/lspkind.nvim](https://github.com/onsails/lspkind.nvim) | completion kind icons |
| [saadparwaiz1/cmp_luasnip](https://github.com/saadparwaiz1/cmp_luasnip) | snippet completion |
| [tpope/vim-fugitive](https://github.com/tpope/vim-fugitive) | Git integration |
| [williamboman/mason-lspconfig.nvim](https://github.com/williamboman/mason-lspconfig.nvim) | LSP installation |
| [williamboman/mason.nvim](https://github.com/williamboman/mason.nvim) | tool installation |

Plugin specs deliberately carry no `version`/`tag` pins, so `:Lazy update` can
follow upstream. The only pins are compatibility requirements: `nvim-treesitter`
must track `main` (the rewritten, 0.11+ API) and `harpoon` must track `harpoon2`
(upstream `master` is the deprecated v1). `lazy-lock.json` is the only commit
pin; refresh it with `:Lazy update`.

## todo

- TODO.md in this directory: breadcrumb + task list for prose linting
  (markdownlint, proselint/vale/write-good tuning, the nvim-lint setup).

## technical writing

Prose linting (via nvim-lint) runs everywhere English is expected:

| tool | role | when it runs |
| --- | --- | --- |
| [markdownlint-cli2][mdl] | structural (MD041 title; MD013 line length off) | markdown — open/save |
| [vale][vale] | voice/style (Microsoft/Google/write-good styles) | markdown/tex/text — open/save |
| [proselint][proselint] | usage nits (weasel, hedging, repetition) | markdown/tex — open/save |
| [write-good][wg] | light heuristics (passive/weasel/adverbs off) | markdown/tex — open/save |
| [typos][typos] | misspellings in code comments/strings | all code fts — open/save |

Markdown and LaTeX get the same prose-linting feature set: vale + proselint +
write-good + typos, with Markdown adding markdownlint. Every tool is installed
through Mason; anything Mason does not ship (chktex, LanguageTool) is not wired
in.

Line-length noise is off by default: `MD013` is disabled in
`markdownlint/.markdownlint.jsonc`, which is passed to markdownlint-cli2 as a
*base* config. Projects can still re-enable it with their own
`.markdownlint*` file.

**On by demand:** prose linting is **off by default**. Turn it on when you want
feedback, then off again when you don't:

| control | effect |
| --- | --- |
| `:ProseLint` | enable for the session (runs linters on current buffers) |
| `:ProseLintOff` | disable and clear diagnostics |
| `:ProseLintToggle` / `\lp` | toggle (localleader = `\`) |

State is exposed as `vim.g.prose_linting_enabled`, `toggle_prose_linting()`, and
`set_prose_linting(bool)`.

- Config lives in `lua/plugins/lint.lua`; PATH + `VALE_CONFIG_PATH` in
  `lua/config/options.lua`; markdownlint base config in `markdownlint/`.
- Binaries: all Mason-managed (`markdownlint-cli2`, `proselint`, `vale`,
  `write-good`, `typos`) — `lua/plugins/lsp.lua` installs any that are missing.
- Vale uses `~/.config/nvim/vale/.vale.ini` (+ synced styles) as the fallback;
  a project can override by committing its own `.vale.ini`/`styles/`.

[mdl]: https://github.com/DavidAnson/markdownlint-cli2
[vale]: https://vale.sh
[proselint]: http://proselint.com
[wg]: https://github.com/btford/write-good
[typos]: https://github.com/crate-ci/typos


## inspiration
 - [0 to LSP : Neovim RC From Scratch](https://youtu.be/w7i4amO_zaE)
 - [A guide to supercharged mathematical typesetting](https://ejmastnak.com/tutorials/vim-latex/intro/)
 - [ConsistencyPLS Reddit comment](https://www.reddit.com/r/neovim/comments/v31ft4/comment/iavqkcn/)
 - [How to Do 90% of What Plugins Do (With Just Vim)](https://www.youtube.com/watch?v=XA2WjJbmmoM)
