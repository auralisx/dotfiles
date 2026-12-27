vim.pack.add({
	"https://github.com/nvim-mini/mini.ai",
	"https://github.com/nvim-mini/mini.pairs",
	"https://github.com/nvim-mini/mini.surround",
	"https://github.com/folke/flash.nvim",
})

require("features.keys").group("gs", "+Surround")

vim.schedule(function()
	require("mini.ai").setup({
		mappings = {
			around_next = "aN",
			inside_next = "iN",
			around_last = "aL",
			inside_last = "iL",
		},
	})
	require("mini.pairs").setup()
	require("mini.surround").setup({
		mappings = {
			add = "gsa",
			delete = "gsd",
			find = "gsf",
			find_left = "gsF",
			highlight = "gsh",
			replace = "gsr",

			suffix_last = "l",
			suffix_next = "n",
		},
	})

	vim.keymap.set({ "n", "x", "o" }, "s", function()
		require("flash").jump()
	end, { desc = "Flash" })
	vim.keymap.set({ "n", "x", "o" }, "S", function()
		require("flash").treesitter()
	end, { desc = "Flash Treesitter" })
	vim.keymap.set("o", "r", function()
		require("flash").remote()
	end, { desc = "Remote Flash" })
	vim.keymap.set({ "o", "x" }, "R", function()
		require("flash").treesitter_search()
	end, { desc = "Treesitter Search" })
	vim.keymap.set({ "c" }, "<c-s>", function()
		require("flash").toggle()
	end, { desc = "Toggle Flash Search" })
	vim.keymap.set({ "n", "x", "o" }, "<c-space>", function()
		require("flash").treesitter({
			actions = {
				["<c-space>"] = "next",
				["<BS>"] = "prev",
			},
		})
	end, { desc = "Treesitter Incremental Selection" })
end)
