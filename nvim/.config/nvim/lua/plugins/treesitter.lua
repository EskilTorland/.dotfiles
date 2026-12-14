return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.install({
				"c",
				"lua",
				"vim",
				"vimdoc",
				"query",
				"javascript",
				"typescript",
				"tsx",
				"c_sharp",
				"markdown",
				"markdown_inline",
				"go",
				"gomod",
				"gowork",
				"gosum",
				"json",
				"yaml",
				"hcl",
				"terraform",
			})

			-- Highlight every buffer that has a parser, installing missing parsers on first use
			local available = ts.get_available()
			vim.api.nvim_create_autocmd("FileType", {
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang then
						return
					end
					if vim.treesitter.language.add(lang) then
						vim.treesitter.start(args.buf, lang)
					elseif vim.tbl_contains(available, lang) then
						ts.install(lang):await(vim.schedule_wrap(function()
							if vim.api.nvim_buf_is_valid(args.buf) then
								vim.treesitter.start(args.buf, lang)
							end
						end))
					end
				end,
			})
		end,
	},
}
