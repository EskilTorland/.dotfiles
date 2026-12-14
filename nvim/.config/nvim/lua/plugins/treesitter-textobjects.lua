return {
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
				move = { set_jumps = true },
			})

			local select = require("nvim-treesitter-textobjects.select")
			local move = require("nvim-treesitter-textobjects.move")
			local swap = require("nvim-treesitter-textobjects.swap")

			local selections = {
				af = { "@function.outer", "Around function" },
				["if"] = { "@function.inner", "Inside function" },
				ac = { "@class.outer", "Around class" },
				ic = { "@class.inner", "Inside class" },
				aa = { "@parameter.outer", "Around argument" },
				ia = { "@parameter.inner", "Inside argument" },
				ai = { "@conditional.outer", "Around conditional" },
				ii = { "@conditional.inner", "Inside conditional" },
				al = { "@loop.outer", "Around loop" },
				il = { "@loop.inner", "Inside loop" },
			}
			for lhs, spec in pairs(selections) do
				vim.keymap.set({ "x", "o" }, lhs, function()
					select.select_textobject(spec[1], "textobjects")
				end, { desc = spec[2] })
			end

			-- These work via æ/ø remaps (æm = ]m, øm = [m)
			local moves = {
				["]m"] = { move.goto_next_start, "@function.outer", "Next function start" },
				["]c"] = { move.goto_next_start, "@class.outer", "Next class start" },
				["]a"] = { move.goto_next_start, "@parameter.outer", "Next argument" },
				["]M"] = { move.goto_next_end, "@function.outer", "Next function end" },
				["]C"] = { move.goto_next_end, "@class.outer", "Next class end" },
				["[m"] = { move.goto_previous_start, "@function.outer", "Prev function start" },
				["[c"] = { move.goto_previous_start, "@class.outer", "Prev class start" },
				["[a"] = { move.goto_previous_start, "@parameter.outer", "Prev argument" },
				["[M"] = { move.goto_previous_end, "@function.outer", "Prev function end" },
				["[C"] = { move.goto_previous_end, "@class.outer", "Prev class end" },
			}
			for lhs, spec in pairs(moves) do
				vim.keymap.set({ "n", "x", "o" }, lhs, function()
					spec[1](spec[2], "textobjects")
				end, { desc = spec[3] })
			end

			vim.keymap.set("n", "<leader>cx", function()
				swap.swap_next("@parameter.inner")
			end, { desc = "Swap with next argument" })
			vim.keymap.set("n", "<leader>cX", function()
				swap.swap_previous("@parameter.inner")
			end, { desc = "Swap with prev argument" })
		end,
	},
}
