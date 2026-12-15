-- Diffview: side-by-side git diffs with a file panel, file history and merge-conflict view
return {
	"sindrets/diffview.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	cmd = {
		"DiffviewOpen",
		"DiffviewClose",
		"DiffviewToggleFiles",
		"DiffviewFocusFiles",
		"DiffviewRefresh",
		"DiffviewFileHistory",
	},
	keys = {
		{ "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Diffview: open (all changes)" },
		{ "<leader>gc", "<cmd>DiffviewClose<CR>", desc = "Diffview: close" },
		{ "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Diffview: current file history" },
		{ "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "Diffview: repo history" },
		{ "<leader>gh", ":DiffviewFileHistory<CR>", mode = "v", desc = "Diffview: history of selection" },
	},
	opts = {
		enhanced_diff_hl = true,
		view = {
			merge_tool = {
				layout = "diff3_mixed",
			},
		},
	},
}
