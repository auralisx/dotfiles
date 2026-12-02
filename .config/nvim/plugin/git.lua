vim.pack.add({
	"https://github.com/lewis6991/gitsigns.nvim",
})

local keys = require("features.keys")
keys.group("<Leader>h", "+Hunks")

vim.schedule(function()
	require("gitsigns").setup({
		on_attach = function(bufnr)
			local gitsigns = require("gitsigns")

			keys.set({
				{
					"]c",
					function()
						if vim.wo.diff then
							vim.cmd.normal({ "]c", bang = true })
						else
							gitsigns.nav_hunk("next")
						end
					end,
					desc = "Next hunk",
				},
				{
					"[c",
					function()
						if vim.wo.diff then
							vim.cmd.normal({ "[c", bang = true })
						else
							gitsigns.nav_hunk("prev")
						end
					end,
					desc = "Previous hunk",
				},
				{ "<leader>hs", gitsigns.stage_hunk, desc = "Stage hunk" },
				{ "<leader>hr", gitsigns.reset_hunk, desc = "Reset hunk" },
				{
					"<leader>hs",
					function()
						gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
					end,
					mode = "x",
					desc = "Stage selected lines",
				},
				{
					"<leader>hr",
					function()
						gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
					end,
					mode = "x",
					desc = "Reset selected lines",
				},
				{ "<leader>hS", gitsigns.stage_buffer, desc = "Stage buffer" },
				{ "<leader>hR", gitsigns.reset_buffer, desc = "Reset buffer" },
				{ "<leader>hp", gitsigns.preview_hunk, desc = "Preview hunk" },
				{ "<leader>hi", gitsigns.preview_hunk_inline, desc = "Preview hunk inline" },
				{
					"<leader>hb",
					function()
						gitsigns.blame_line({ full = true })
					end,
					desc = "Blame line",
				},
				{ "<leader>hd", gitsigns.diffthis, desc = "Diff against index" },
				{
					"<leader>hD",
					function()
						gitsigns.diffthis("~")
					end,
					desc = "Diff against last commit",
				},
				{
					"<leader>hQ",
					function()
						gitsigns.setqflist("all")
					end,
					desc = "Hunks to quickfix (all files)",
				},
				{ "<leader>hq", gitsigns.setqflist, desc = "Hunks to quickfix" },
				{ "<leader>tb", gitsigns.toggle_current_line_blame, desc = "Toggle line blame" },
				{ "<leader>tw", gitsigns.toggle_word_diff, desc = "Toggle word diff" },
				{ "ih", gitsigns.select_hunk, mode = { "o", "x" }, desc = "Select hunk" },
			}, { buffer = bufnr })
		end,
	})

	-- Add Branch to left of the statusline
	local statusline = require("features.statusline")

	statusline.register("left", function()
		local branch = vim.b.gitsigns_head

		if not branch or branch == "" then
			return ""
		end

		return statusline.hl("Orange", "  " .. branch)
	end)
end)
