return {
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason-lspconfig.nvim",
			"williamboman/mason.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		config = function()
			require("mason").setup()

			-- Tools used by nvim-lint (lua/plugins/lint.lua) and formatter.nvim
			-- (lua/plugins/formatter.lua). They resolve from mason/bin, which
			-- lua/config/options.lua puts on PATH. Anything Mason does not ship is
			-- not part of the pipeline at all.
			local tools = {
				"google-java-format",
				"markdownlint-cli2",
				"ormolu",
				"proselint",
				"typos",
				"vale",
				"write-good",
			}
			local registry = require("mason-registry")
			for _, name in ipairs(tools) do
				local ok, pkg = pcall(registry.get_package, name)
				if ok and not pkg:is_installed() then
					pkg:install()
				end
			end

			-- NOTE If the language server does not have a config defined in `configs`, it is not set up
			local configs = {
				ty = {},
				clangd = require("lsp.clangd"),
				cssls = {},
				eslint = {},
				html = {},
				gopls = {},
				jdtls = {},
				lua_ls = require("lsp.lua_ls"),
				r_language_server = {},
				tailwindcss = {},
				templ = {},
				ts_ls = {},
			}

			require("mason-lspconfig").setup({
				-- Mason installs any configured server that is missing.
				ensure_installed = vim.tbl_keys(configs),
				-- v2 defaults to enabling every *installed* server; keep it to the
				-- servers configured below (otherwise basedpyright, ltex-ls-plus,
				-- etc. attach silently).
				automatic_enable = false,
			})

			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			for server, config in pairs(configs) do
				config.capabilities = capabilities
				vim.lsp.config[server] = config
				vim.lsp.enable(server)
			end

			-- Diagnostics are single-line by default; `<leader>;` expands them to
			-- virtual lines. Both are built into Neovim (0.11+), so no plugin.
			local diagnostics_expanded = false
			local function set_diagnostics_expanded(expanded)
				diagnostics_expanded = expanded
				vim.diagnostic.config({ virtual_text = not expanded, virtual_lines = expanded })
			end
			set_diagnostics_expanded(false)
			vim.keymap.set("", "<leader>;", function()
				set_diagnostics_expanded(not diagnostics_expanded)
			end, { desc = "Toggle multiline diagnostics" })
		end,
	},
	{
		"nvimdev/lspsaga.nvim",
		event = "LspAttach",
		config = function()
			local keys = {
				edit = "<cr>",
				-- tabe = "t",
				vsplit = "v",
				split = "s",
			}

			require("lspsaga").setup({
				symbol_in_winbar = {
					enable = false,
				},
				definition = {
					keys = keys,
				},
				finder = {
					keys = keys,
				},
				rename = {
					auto_save = true,
				},
				beacon = {
					enable = false,
				},
				lightbulb = {
					enable = false,
				},
			})

			vim.keymap.set("n", "<leader>]d", function()
				vim.diagnostic.jump({ count = 1, float = true })
			end, { desc = "Jump to next diagnostic" })
			vim.keymap.set("n", "<leader>[d", function()
				vim.diagnostic.jump({ count = -1, float = true })
			end, { desc = "Jump to previous diagnostic" })
			vim.keymap.set("n", "<leader>..", "<cmd>Lspsaga code_action<cr>", { desc = "Perform code action" })
			vim.keymap.set("n", "<leader>.f", "<cmd>Format<cr>", { desc = "Format this buffer" })
			vim.keymap.set("n", "<leader>h", "<cmd>Lspsaga hover_doc<cr>", { desc = "Hover the symbol" })
			vim.keymap.set("n", "<leader>r", "<cmd>Lspsaga rename ++project<cr>", { desc = "Rename the symbol" })
            vim.keymap.set("n", '<leader>`', '<cmd>Lspsaga term_toggle<cr>', { desc = "Open a temporary terminal" })


			vim.keymap.set(
				"n",
				"<leader>u",
				"<cmd>Lspsaga finder<cr>",
				{ desc = "Find usages for the symbol underneath the cursor" }
			)
			vim.keymap.set(
				"n",
				"<leader>d",
				"<cmd>Lspsaga peek_definition<cr>",
				{ desc = "View the symbol definition" }
			)
			vim.keymap.set(
				"n",
				"<leader>D",
				"<cmd>Lspsaga goto_definition<cr>",
				{ desc = "Jump to the symbol definition" }
			)
			vim.keymap.set(
				"n",
				"<leader>s",
				require("telescope.builtin").lsp_document_symbols,
				{ desc = "Display the buffer symbols" }
			)
		end,
	},
	-- Version/tag pins are deliberately avoided so `:Lazy update` can follow
	-- upstream; only real compatibility constraints stay pinned (see below).
	{
		"mrcjkb/haskell-tools.nvim",
		lazy = false,
	},
	{
		"R-nvim/R.nvim",
		config = require("lsp.r_nvim"),
		lazy = false,
	},
	{
		"lervag/vimtex",
		lazy = false,
		init = function()
			vim.g.vimtex_view_method = "zathura"
		end,
	},
	{
		"mfussenegger/nvim-jdtls",
	},
	{
		"mrcjkb/rustaceanvim",
		lazy = false,
	},
}
