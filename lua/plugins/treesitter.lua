return {
	"nvim-treesitter/nvim-treesitter",
	-- `master` is frozen and breaks on Neovim 0.12; `main` needs the tree-sitter CLI
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		ts.install({
			"bash", "c", "c_sharp", "cmake", "cpp", "css", "csv", "dart", "diff", "dockerfile",
			"git_config", "gitcommit", "gitignore", "gn", "go", "gomod", "gosum", "gowork", "hcl",
			"html", "htmldjango", "ini", "javascript", "jinja", "jsdoc", "json", "just", "lua",
			"luadoc", "luap", "make", "markdown", "markdown_inline", "meson", "python", "query",
			"regex", "requirements", "rust", "sql", "ssh_config", "svelte", "swift",
			"templ", "toml", "tsx", "typescript", "vim", "vimdoc", "xml", "yaml", "zig",
		})

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(args)
				-- replaces auto_install: fetch the parser the first time a filetype opens
				local lang = vim.treesitter.language.get_lang(args.match)
				if lang and vim.list_contains(ts.get_available(), lang) and not pcall(vim.treesitter.start, args.buf) then
					ts.install(lang):await(function() pcall(vim.treesitter.start, args.buf) end)
				end
			end,
		})
	end,
}
