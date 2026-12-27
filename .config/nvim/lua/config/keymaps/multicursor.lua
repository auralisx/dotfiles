require("features.keys").group("<Leader>q", "+Multicursor")

vim.keymap.set({ "n", "x" }, "<A-c>", function()
	require("features.multicursor").add_next()
end, { desc = "Add cursor on next match" })

vim.keymap.set({ "n", "x" }, "<leader>qa", function()
	require("features.multicursor").add_all()
end, { desc = "Add cursors on all matches" })

vim.keymap.set("n", "<leader>q=", function()
	require("features.multicursor").align()
end, { desc = "Align cursors" })

vim.keymap.set("n", "<leader>qd", function()
	require("features.multicursor").drop_current()
end, { desc = "Drop cursor, jump to closest" })
