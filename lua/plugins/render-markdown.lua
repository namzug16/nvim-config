return {
	"MeanderingProgrammer/render-markdown.nvim",
	ft = { "markdown" },
	cmd = { "RenderMarkdown" },
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",
	},
	opts = {
		heading = {
			width = "full",
			border = true,
			border_virtual = true,
			above = " ",
			below = " ",
			backgrounds = {
				"RenderMarkdownH1Bg", "RenderMarkdownH2Bg", "RenderMarkdownH3Bg",
				"RenderMarkdownH4Bg", "RenderMarkdownH5Bg", "RenderMarkdownH6Bg",
			},
		},
		code = {
			highlight = "RenderMarkdownCode",
			highlight_border = "RenderMarkdownCode",
			highlight_inline = "RenderMarkdownCodeInline",
		},
	},
	config = function(_, opts)
		require("render-markdown").setup(opts)

		local function highlights()
			local palette = require("noctishc.palette")
			vim.api.nvim_set_hl(0, "RenderMarkdownCode", { bg = palette.darkerDiscreetGray })
			vim.api.nvim_set_hl(0, "RenderMarkdownCodeInline", { fg = palette.whiteText, bg = palette.darkGray })
			local accents = {
				palette.light_blue, palette.pastelYellow, palette.light_green,
				palette.cyan, palette.ui_purple, palette.sweetPink,
			}
			for level, accent in ipairs(accents) do
				vim.api.nvim_set_hl(0, "RenderMarkdownH" .. level .. "Bg", { fg = palette.bg, bg = accent, bold = true })
				vim.api.nvim_set_hl(0, "RenderMarkdownH" .. level, { fg = palette.bg, bg = accent, bold = true })
			end
		end

		highlights()
		vim.api.nvim_create_autocmd("ColorScheme", {
			group = vim.api.nvim_create_augroup("RenderMarkdownHighlights", { clear = true }),
			callback = highlights,
		})
	end,
}
