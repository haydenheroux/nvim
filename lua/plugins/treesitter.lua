return {
	{
		"nvim-treesitter/nvim-treesitter",
		-- `main` is the rewrite for Neovim 0.11+ / 0.12. It also provides the
		-- modules this config already used (`nvim-treesitter.config` /
		-- `nvim-treesitter.install`). Do not pin `master`: it is archived, and
		-- its custom directives break on Neovim 0.12 (captures are TSNode[]).
		branch = "main",
		-- The rewrite does not support lazy-loading.
		lazy = false,
		build = ":TSUpdate",
		config = function()
			-- No-op for parsers that are already installed (and whose queries
			-- have been linked into the install dir).
			require("nvim-treesitter").install({
				"bash",
				"comment",
				"csv",
				"go",
				"json",
				"latex",
				"lua",
				"markdown",
				"markdown_inline",
				"r",
				"rnoweb",
				"rust",
				"tsx",
				"yaml",
			})
		end,
	},
	{
		"VPavliashvili/json-nvim",
		ft = "json",
	},
}
