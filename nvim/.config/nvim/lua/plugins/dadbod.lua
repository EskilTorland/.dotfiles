-- Work connections live in the gitignored lua/local/dadbod.lua (see that file for the format)
local projects = {}
if vim.api.nvim_get_runtime_file("lua/local/dadbod.lua", false)[1] then
	projects = require("local.dadbod")
end

local refresh_cmds = vim.tbl_map(function(p)
	return p.cmd
end, projects)

local refresh_keys = vim.tbl_map(function(p)
	return { p.key, "<cmd>" .. p.cmd .. "<cr>", desc = p.desc }
end, projects)

return {
	{
		"tpope/vim-dadbod",
		dependencies = {
			"kristijanhusak/vim-dadbod-ui",
			"kristijanhusak/vim-dadbod-completion",
		},
		cmd = vim.list_extend({ "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" }, refresh_cmds),
		init = function()
			vim.g.db_ui_use_nerd_fonts = 1
			vim.g.db_ui_show_database_icon = 1
			vim.g.db_ui_force_echo_notifications = 1
			vim.g.db_ui_win_position = "left"
			vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
			-- Cap column width in the horizontal result table so a single wide
			-- text column doesn't blow out the layout. Use <Leader>R in the
			-- dbout buffer to toggle expanded (vertical) layout for full values.
			vim.g.dbout_list_max_column_width = 80
		end,
		config = function()
			-- Passwords are pulled from each env's Key Vault on demand, never persisted, never committed.

			-- RFC 3986 percent-encode for the userinfo/password component of a URI.
			local function urlencode(s)
				return (s:gsub("[^%w%-_.~]", function(c)
					return string.format("%%%02X", string.byte(c))
				end))
			end

			-- Build a refresh command that merges its connections into vim.g.dbs.
			-- Each call only replaces its own prefixed keys, so multiple projects coexist.
			local function make_refresh(p)
				vim.api.nvim_create_user_command(p.cmd, function()
					local dbs = vim.g.dbs or {}
					-- Drop prior entries owned by this project
					for k in pairs(dbs) do
						if k:sub(1, #p.prefix + 1) == p.prefix .. "_" then
							dbs[k] = nil
						end
					end
					local count = 0
					for _, e in ipairs(p.envs) do
						for _, r in ipairs(e.roles) do
							local pw = vim.fn.trim(vim.fn.system({
								"az", "keyvault", "secret", "show",
								"--subscription", e.sub,
								"--vault-name", p.vault(e),
								"--name", r.secret,
								"--query", "value", "-o", "tsv",
							}))
							if vim.v.shell_error == 0 and pw ~= "" then
								local key = p.prefix .. "_" .. e.env .. (r.suffix or "")
								dbs[key] = p.url(e, r, urlencode(pw))
								count = count + 1
							else
								vim.notify(
									p.cmd .. ": failed to fetch " .. e.env .. "/" .. r.secret,
									vim.log.levels.WARN
								)
							end
						end
					end
					vim.g.dbs = dbs
					vim.notify(p.cmd .. ": " .. count .. " connections loaded", vim.log.levels.INFO)
				end, { desc = p.desc })
			end

			for _, p in ipairs(projects) do
				make_refresh(p)
			end

			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "sql", "mysql", "plsql" },
				callback = function()
					require("blink.cmp").add_filetype_source("sql", "dadbod")
				end,
			})

			vim.api.nvim_create_autocmd("FileType", {
				pattern = "dbout",
				callback = function()
					vim.opt_local.wrap = true
					vim.opt_local.linebreak = true
				end,
			})
		end,
		keys = vim.list_extend({
			{ "<leader>Du", "<cmd>DBUIToggle<cr>", desc = "Toggle DBUI" },
			{ "<leader>Df", "<cmd>DBUIFindBuffer<cr>", desc = "Find DB buffer" },
			{ "<leader>Da", "<cmd>DBUIAddConnection<cr>", desc = "Add DB connection" },
		}, refresh_keys),
	},
	{
		"saghen/blink.cmp",
		opts = {
			sources = {
				providers = {
					dadbod = {
						name = "Dadbod",
						module = "vim_dadbod_completion.blink",
					},
				},
			},
		},
	},
}
