local keys = require("features.keys")
keys.group("<Leader>y", "+Yank")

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
	noremap = true,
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
	noremap = true,
	silent = true,
})

vim.keymap.set("n", "<leader>yy", "<cmd>keepjumps normal! ggVG<cr>", { desc = "Select all" })
