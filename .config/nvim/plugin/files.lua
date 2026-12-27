vim.pack.add({
	"https://github.com/mikavilpas/yazi.nvim",
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/MagicDuck/grug-far.nvim",
})
require("yazi").setup({})

vim.schedule(function()
	-- Yazi
	-- vim.keymap.set("n", "<leader>ty", "<cmd>Yazi toggle<cr>", { desc = "Resume the last yazi session" })
	vim.keymap.set("n", "<leader>ty", function()
		if vim.bo.buftype == "" and vim.fn.expand("%:p") ~= "" then
			vim.cmd("Yazi")
		else
			vim.cmd("Yazi cwd")
		end
	end, { desc = "Toggle Yazi" })

	-- Search and Replace
	local grug_configured = false
	vim.keymap.set({ "n", "x" }, "<leader>sr", function()
		local grug = require("grug-far")
		if not grug_configured then
			grug.setup({})
			grug_configured = true
		end
		local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
		grug.open({
			transient = true,
			prefills = {
				filesFilter = ext and ext ~= "" and "*." .. ext or nil,
			},
		})
	end, { desc = "Search and Replace" })
end)
