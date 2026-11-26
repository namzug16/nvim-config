return {
	"nvim-treesitter/nvim-treesitter",
	-- upstream default is now `main`, which removed nvim-treesitter.configs
	branch = "master",
	build = ":TSUpdate",
	config = function()
		local configs = require("nvim-treesitter.configs")

		configs.setup({
			auto_install = true,
			highlight = { enable = true },
		})
	end,
}
