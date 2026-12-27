local keys = require("features.keys")
keys.group("<Leader>y", "+Yank")

-- System clipboard yank & paste
vim.keymap.set({ "n", "x" }, "gy", '"+y', { desc = "Yank to clipboard" })
vim.keymap.set("n", "gY", '"+y$', { desc = "Yank to end of line (clipboard)" })
vim.keymap.set({ "n", "x" }, "gp", '"+p', { desc = "Paste from clipboard" })
vim.keymap.set({ "n", "x" }, "gP", '"+P', { desc = "Paste before from clipboard" })

-- Yank reference
vim.keymap.set(
	{ "n", "x" },
	"<leader>yar",
	require("features.reference").reference,
	{ desc = "Copy file:line reference" }
)

-- Yank file path (relative and absolute)
vim.keymap.set("n", "<leader>yrp", function()
	local path = vim.fn.expand("%:.")
	vim.fn.setreg("+", path)
	vim.notify(path, vim.log.levels.INFO, {
		title = "Yanked relative path",
	})
end, {
	desc = "Yank relative path",
	silent = true,
})

vim.keymap.set("n", "<leader>yap", function()
	local path = vim.fn.expand("%:p")
	vim.fn.setreg("+", path)
	vim.notify(path, vim.log.levels.INFO, {
		title = "Yanked absolute path",
	})
end, {
	desc = "Yank absolute path",
	silent = true,
})
