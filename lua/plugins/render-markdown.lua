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
}
