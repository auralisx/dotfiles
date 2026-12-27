require("features.keys").group("<Leader><Tab>", "+Tabs")

vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer", silent = true })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer", silent = true })

vim.keymap.set("n", "<leader><Tab>n", "<cmd>tabnew<cr>", { desc = "New tab", silent = true })
vim.keymap.set("n", "<leader><Tab>q", "<cmd>tabclose<cr>", { desc = "Close tab", silent = true })
vim.keymap.set("n", "<leader><Tab>s", "<cmd>tab split<cr>", { desc = "Split to new tab", silent = true })
vim.keymap.set("n", "<leader><Tab>]", "<cmd>tabnext<cr>", { desc = "Next tab", silent = true })
vim.keymap.set("n", "<leader><Tab>[", "<cmd>tabprevious<cr>", { desc = "Previous tab", silent = true })

vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
