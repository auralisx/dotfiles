vim.pack.add({
	"https://github.com/MagicDuck/grug-far.nvim",
})

vim.schedule(function()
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
