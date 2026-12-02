-- Technical-writing lens: grammar checkers, linters, and style guides.
--
-- Goals (from TODO.md):
--   * run everywhere English is expected: Markdown, LaTeX, git commit messages,
--     and English in code comments/identifiers.
--   * grammar/style signal without the noise (write-good tuned off its
--     noisiest heuristics).
--   * project-configurable, not just global (markdownlint-cli2 auto-discovers
--     repo config; Vale only activates when a `.vale.ini` exists in the project).
--
-- Linters used per filetype (via nvim-lint):
--   markdown/mdown : markdownlint-cli2 + vale + proselint + write_good + typos
--   tex/plaintex   : vale + proselint + write_good + typos
--   rnoweb         : vale + proselint + write_good + typos
--   gitcommit      : proselint + write_good + typos
--   code filetypes : typos (catches comment/string/identifier misspellings)
--
-- Vale understands LaTeX: it ignores \commands, math, and \texttt so only
-- running prose is judged.
--
-- Every tool here is installed by Mason (see lua/plugins/lsp.lua). Tools Mason
-- does not ship (chktex, LanguageTool) are deliberately not wired in.
return {
	{
		"mfussenegger/nvim-lint",
		config = function()
			local lint = require("lint")

			-- write-good: imperative how-to prose reads as "passive" a lot. Disable
			-- its noisiest heuristics (passive voice, weasel / "very"-class, adverbs)
			-- and keep the rest at INFO so it never hogs the diagnostic gutter.
			lint.linters.write_good.args = { "--parse", "--no-passive", "--no-weasel", "--no-adverbs" }

			-- markdownlint-cli2: disable MD013/line-length by default (too noisy for
			-- reflowed technical prose). ProseLint has no line-length check, so this
			-- was the only source of line-length diagnostics. The config is a *base*:
			-- a project's own .markdownlint* config still merges on top of it.
			lint.linters["markdownlint-cli2"].args = {
				"--config",
				vim.fs.joinpath(vim.fn.stdpath("config"), "markdownlint", ".markdownlint.jsonc"),
			}

			-- Cheap linters, run on the live path (open, save, leave insert).
			lint.linters_by_ft = {
				-- Prose
				markdown  = { "markdownlint-cli2", "vale", "proselint", "write_good", "typos" },
				mdown     = { "markdownlint-cli2", "vale", "proselint", "write_good", "typos" },
				tex       = { "vale", "proselint", "write_good", "typos" },
				plaintex  = { "vale", "proselint", "write_good", "typos" },
				context   = { "vale", "proselint", "write_good", "typos" },
				rnoweb    = { "vale", "proselint", "write_good", "typos" },
				gitcommit = { "proselint", "write_good", "typos" },
				text      = { "vale", "proselint", "write_good", "typos" },
				-- English in code comments/strings/identifiers
				lua       = { "typos" },
				python    = { "typos" },
				c         = { "typos" },
				cpp       = { "typos" },
				go        = { "typos" },
				java      = { "typos" },
				javascript = { "typos" },
				typescript = { "typos" },
				sh        = { "typos" },
				zsh       = { "typos" },
				rust      = { "typos" },
				ruby      = { "typos" },
				vim       = { "typos" },
			}

			-- Module-level (not buffer-local) enabled flag so it applies to every buffer
			-- and the autocmd guards below can check it.
			--
			-- Prose linting is OFF by default: turn it on per-session when you want
			-- feedback (see `:ProseLint` / <localleader>lp below).
			local prose_enabled = false
			vim.g.prose_linting_enabled = false

			-- Fast path: cheap linters on open / save / leaving insert mode.
			vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
				callback = function()
					if not prose_enabled then
						return
					end
					lint.try_lint()
				end,
			})

			local names = vim.tbl_keys(lint.linters_by_ft)
			local function clear_all_lint_diags()
				for _, ft in ipairs(names) do
					for _, linter in ipairs(lint.linters_by_ft[ft] or {}) do
						local ns = lint.get_namespace(linter)
						if ns then
							vim.diagnostic.reset(ns)
						end
					end
				end
			end

			local function set_prose_enabled(v)
				prose_enabled = v
				vim.g.prose_linting_enabled = v
				if v then
					-- Re-run the fast linters so current buffers pick up diagnostics again.
					lint.try_lint()
				else
					clear_all_lint_diags()
				end
				vim.notify("Prose linting " .. (v and "enabled" or "disabled"),
					vim.log.levels.INFO, { title = "nvim-lint" })
			end

			local function toggle()
				set_prose_enabled(not prose_enabled)
			end

			vim.keymap.set("n", "<localleader>lp", toggle,
				{ desc = "Toggle prose linting" })

			-- Explicit commands (default is off, so `:ProseLint` is the main way in).
			vim.api.nvim_create_user_command("ProseLint", function()
				set_prose_enabled(true)
			end, { desc = "Enable prose linting for this session" })
			vim.api.nvim_create_user_command("ProseLintOff", function()
				set_prose_enabled(false)
			end, { desc = "Disable prose linting for this session" })
			vim.api.nvim_create_user_command("ProseLintToggle", toggle,
				{ desc = "Toggle prose linting" })

			-- Also expose for `vim`/`:lua` use.
			_G.toggle_prose_linting = toggle
			_G.set_prose_linting = set_prose_enabled
		end,
	},
}