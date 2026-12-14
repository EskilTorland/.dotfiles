return {
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local colors = {
				bg = "#1F1F28", -- kanagawa-wave background
				fg = "#bbc2cf",
				yellow = "#ECBE7B",
				cyan = "#008080",
				darkblue = "#081633",
				green = "#98be65",
				orange = "#FF8800",
				violet = "#a9a1e1",
				magenta = "#c678dd",
				blue = "#51afef",
				red = "#ec5f67",
			}

			local conditions = {
				buffer_not_empty = function()
					return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
				end,
				hide_in_width = function()
					return vim.fn.winwidth(0) > 80
				end,
				check_git_workspace = function()
					local filepath = vim.fn.expand("%:p:h")
					local gitdir = vim.fn.finddir(".git", filepath .. ";")
					return gitdir and #gitdir > 0 and #gitdir < #filepath
				end,
			}

			local config = {
				options = {
					component_separators = "",
					section_separators = "",
					theme = {
						normal = { c = { fg = colors.fg, bg = colors.bg } },
						inactive = { c = { fg = colors.fg, bg = colors.bg } },
					},
				},
				sections = {
					lualine_a = {},
					lualine_b = {},
					lualine_y = {},
					lualine_z = {},
					lualine_c = {},
					lualine_x = {},
				},
				inactive_sections = {
					lualine_a = {},
					lualine_b = {},
					lualine_y = {},
					lualine_z = {},
					lualine_c = {},
					lualine_x = {},
				},
			}

			local function ins_left(component)
				table.insert(config.sections.lualine_c, component)
			end

			local function ins_right(component)
				table.insert(config.sections.lualine_x, component)
			end

			ins_left({
				function()
					return " "
				end,
				padding = { left = 1, right = 0 },
			})

			local mode_color = {
				n = colors.red,
				i = colors.green,
				v = colors.blue,
				V = colors.blue,
				["\22"] = colors.blue,
				c = colors.magenta,
				s = colors.orange,
				S = colors.orange,
				["\19"] = colors.orange,
				R = colors.violet,
				r = colors.cyan,
				["!"] = colors.red,
				t = colors.red,
			}

			ins_left({
				"mode",
				fmt = function(str)
					return str:sub(1, 1) .. str:sub(2):lower()
				end,
				color = function()
					return { fg = mode_color[vim.fn.mode():sub(1, 1)] }
				end,
			})

			ins_left({
				"filename",
				cond = conditions.buffer_not_empty,
				color = { fg = colors.magenta, gui = "bold" },
			})

			ins_left({
				"filetype",
				cond = conditions.buffer_not_empty,
			})

			ins_left({ "location" })

			ins_left({
				"diagnostics",
				sources = { "nvim_diagnostic" },
				symbols = { error = " ", warn = " ", info = " ", hint = " " },
				diagnostics_color = {
					error = { fg = colors.red },
					warn = { fg = colors.yellow },
					info = { fg = colors.cyan },
				},
			})

			ins_left({
				function()
					return vim.lsp.status()
				end,
				icon = " LSP:",
				color = { fg = "#ffffff", gui = "bold" },
			})

			ins_left({
				"o:encoding",
				fmt = string.upper,
				cond = conditions.hide_in_width,
				color = { fg = colors.green, gui = "bold" },
			})

			ins_left({
				"fileformat",
				fmt = string.upper,
				icons_enabled = true,
				color = { fg = colors.green, gui = "bold" },
			})

			ins_left({
				"branch",
				icon = "",
				color = { fg = colors.violet, gui = "bold" },
			})

			ins_left({
				"diff",
				symbols = { added = " ", modified = "󰝤 ", removed = " " },
				diff_color = {
					added = { fg = colors.green },
					modified = { fg = colors.orange },
					removed = { fg = colors.red },
				},
				cond = conditions.hide_in_width,
			})

			ins_right({
				function()
					return " "
				end,
				padding = { left = 0, right = 1 },
			})

			require("lualine").setup(config)
		end,
	},
}
