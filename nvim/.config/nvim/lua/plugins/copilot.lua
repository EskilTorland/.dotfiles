return {
	{
		"zbirenbaum/copilot.lua",
		cmd = "Copilot",
		event = "InsertEnter",
		dependencies = {
			"fang2hou/blink-copilot",
		},
		opts = {
			panel = { enabled = false },
			suggestion = { enabled = false },
			filetypes = { markdown = true },
		},
	},
}
