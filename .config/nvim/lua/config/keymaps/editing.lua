vim.keymap.set({ "n", "x" }, "<C-c>", '"+y', { desc = "Copy to clipboard" })
vim.keymap.set("n", "gp", '"+p', { desc = "Paste from clipboard" })
vim.keymap.set("x", "gp", '"+P', { desc = "Paste from clipboard" })
vim.keymap.set("x", "<C-x>", '"+d', { desc = "Cut to clipboard" })

vim.keymap.set("n", "]p", "m`o<Esc>p``", { desc = "Paste below", silent = true })
vim.keymap.set("n", "[p", "m`O<Esc>p``", { desc = "Paste above", silent = true })

vim.keymap.set(
	"n",
	"gV",
	'"g`[" . strpart(getregtype(), 0, 1) . "g`]"',
	{ expr = true, replace_keycodes = false, desc = "Visually select changed text" }
)
vim.keymap.set("x", "g/", "<esc>/\\%V", { silent = false, desc = "Search inside visual selection" })

vim.keymap.set("n", "<A-down>", ":m .+1<CR>==", { desc = "Move line down", silent = true })
vim.keymap.set("n", "<A-up>", ":m .-2<CR>==", { desc = "Move line up", silent = true })
vim.keymap.set("i", "<A-down>", "<Esc>:m .+1<CR>==gi", { desc = "Move line down", silent = true })
vim.keymap.set("i", "<A-up>", "<Esc>:m .-2<CR>==gi", { desc = "Move line up", silent = true })
vim.keymap.set("x", "<A-down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
vim.keymap.set("x", "<A-up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })

vim.keymap.set("n", "<leader>zf", "zMzvzz", { desc = "Focus current fold", silent = true })
vim.keymap.set("n", "zj", "zcjzOzz", { desc = "Close fold, open next", silent = true })
vim.keymap.set("n", "zk", "zckzOzz", { desc = "Close fold, open previous", silent = true })

vim.keymap.set("i", "jk", "<Esc>", { desc = "Exit insert mode" })

for _, ch in ipairs({ ";", "," }) do
	vim.keymap.set("i", "<A-" .. ch .. ">", function()
		local row, col = unpack(vim.api.nvim_win_get_cursor(0))
		local line = vim.api.nvim_get_current_line()
		vim.api.nvim_buf_set_text(0, row - 1, #line, row - 1, #line, { ch })
		vim.api.nvim_win_set_cursor(0, { row, col })
	end, { desc = "Insert " .. ch .. " at end" })
end

vim.keymap.set("i", "<C-a>", "<Esc>ggVG", { desc = "Select all" })
vim.keymap.set("i", "<C-z>", "<C-o>u", { desc = "Undo" })
vim.keymap.set("i", "<C-v>", "<C-r><C-o>+", { desc = "Paste from clipboard" })

vim.keymap.set("n", "<leader>cc", "g~iw", { desc = "Toggle case of word" })
vim.keymap.set("x", "<leader>cc", "g~", { desc = "Toggle case of selection" })
