return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	config = function()
		local configs = require("nvim-treesitter.configs")

		configs.setup({
			ensure_installed = {
				-- golang
				"go",
				"gomod",
				"gowork",
				"gosum",
				"templ",
				"dart",
				"markdown",
				"markdown_inline",
			},
			auto_install = true,
			sync_install = false,
			highlight = { enable = true },
			indent = {
				enable = true,
				disable = { "dart" },
			},
		})
	end,
}
