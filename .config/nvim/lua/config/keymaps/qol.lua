vim.keymap.set({ "n", "x" }, "c", '"_c', { desc = "Change without yank" })
vim.keymap.set({ "n", "x" }, "C", '"_C', { desc = "Change without yank" })
vim.keymap.set("n", "cc", '"_cc', { desc = "Change without yank" })
vim.keymap.set({ "n", "x" }, "x", '"_x', { desc = "Delete without yank" })

vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Move down (by screen line)" })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Move up (by screen line)" })

vim.keymap.set("x", "<", "<gv", { silent = true, desc = "Indent left and preserve selection" })
vim.keymap.set("x", ">", ">gv", { silent = true, desc = "Indent right and preserve selection" })

vim.keymap.set("n", "n", "'Nn'[v:searchforward].'zzzv'", { expr = true, desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "'nN'[v:searchforward].'zzzv'", { expr = true, desc = "Previous search result (centered)" })
vim.keymap.set({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
vim.keymap.set({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Previous search result" })

vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlight" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { silent = true, desc = "Scroll down and center" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { silent = true, desc = "Scroll up and center" })
vim.keymap.set("n", "{", "{zz", { silent = true, desc = "Previous paragraph (centered)" })
vim.keymap.set("n", "}", "}zz", { silent = true, desc = "Next paragraph (centered)" })
vim.keymap.set("n", "g;", "g;zvzz", { silent = true, desc = "Next change (centered)" })
vim.keymap.set("n", "g,", "g,zvzz", { silent = true, desc = "Previous change (centered)" })

for _, key in ipairs({ ",", ".", ";", "?", "!" }) do
	vim.keymap.set("i", key, key .. "<C-g>u", { desc = "Insert '" .. key .. "' with undo break" })
end

vim.keymap.set("n", "J", function()
	local pos = vim.api.nvim_win_get_cursor(0)
	vim.cmd("normal! " .. vim.v.count1 .. "J")
	vim.api.nvim_win_set_cursor(0, pos)
end, { silent = true, desc = "Join lines, restore cursor position" })
