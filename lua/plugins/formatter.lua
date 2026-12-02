return {
	{
		"stevearc/conform.nvim",
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					c = { "clang-format" },
					cpp = { "clang-format" },
					css = { "prettier" },
					go = { "gofmt" },
					haskell = { "ormolu" },
					html = { "prettier" },
					java = { "google-java-format" },
					lua = { "stylua" },
					python = { "black" },
					tex = { "latexindent" },
					typescript = { "prettierd" },
					typescriptreact = { "prettierd" },
				},
			})

			vim.keymap.set("n", "<leader>.f", function()
				require("conform").format({ async = true })
			end, { desc = "Format this buffer" })
		end,
	},
}
