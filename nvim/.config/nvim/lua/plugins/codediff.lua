return {
	{
		"esmuellert/codediff.nvim",
		cmd = "CodeDiff",
		keys = {
			{ "<leader>gd", "<cmd>CodeDiff<cr>", desc = "Review working tree changes" },
			{ "<leader>gD", "<cmd>CodeDiff main...<cr>", desc = "Review branch changes against main" },
			{ "<leader>gh", "<cmd>CodeDiff file HEAD<cr>", desc = "Diff current file against HEAD" },
		},
	},
}
