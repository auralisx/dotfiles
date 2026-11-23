vim.pack.add({
	"https://github.com/folke/tokyonight.nvim",
	"https://github.com/nvim-mini/mini.tabline",
	"https://github.com/nvim-mini/mini.icons",
})

require("tokyonight").setup({})
vim.cmd.colorscheme("tokyonight-night")
require("mini.tabline").setup()
require("mini.icons").setup()
vim.schedule(MiniIcons.mock_nvim_web_devicons)
vim.schedule(MiniIcons.tweak_lsp_kind)

vim.schedule(function()
	vim.pack.add({
		"https://github.com/nvim-mini/mini.clue",
	})
	local miniclue = require("mini.clue")
	miniclue.setup({
		triggers = {
			-- Leader triggers
			{ mode = { "n", "x" }, keys = "<Leader>" },
			-- `[` and `]` keys
			{ mode = "n", keys = "[" },
			{ mode = "n", keys = "]" },

			-- Built-in completion
			{ mode = "i", keys = "<C-x>" },

			-- `g` key
			{ mode = { "n", "x" }, keys = "g" },

			-- Marks
			{ mode = { "n", "x" }, keys = "'" },
			{ mode = { "n", "x" }, keys = "`" },

			-- Registers
			{ mode = { "n", "x" }, keys = '"' },
			{ mode = { "i", "c" }, keys = "<C-r>" },

			-- Window commands
			{ mode = "n", keys = "<C-w>" },

			-- `z` key
			{ mode = { "n", "x" }, keys = "z" },
		},

		clues = {
			-- Enhance this by adding descriptions for <Leader> mapping groups
			miniclue.gen_clues.square_brackets(),
			miniclue.gen_clues.builtin_completion(),
			miniclue.gen_clues.g(),
			miniclue.gen_clues.marks(),
			miniclue.gen_clues.registers(),
			miniclue.gen_clues.windows(),
			miniclue.gen_clues.z(),

			-- <Leader> group names
			{ mode = { "n", "x" }, keys = "<Leader>b", desc = "+Buffer" },
			{ mode = { "n", "x" }, keys = "<Leader>c", desc = "+Code" },
			{ mode = { "n", "x" }, keys = "<Leader>f", desc = "+Find" },
			{ mode = { "n", "x" }, keys = "<Leader>g", desc = "+Git" },
			{ mode = { "n", "x" }, keys = "<Leader>h", desc = "+Hunks" },
			{ mode = { "n", "x" }, keys = "<Leader>n", desc = "+Notifications" },
			{ mode = { "n", "x" }, keys = "<Leader>o", desc = "+Open" },
			{ mode = { "n", "x" }, keys = "<Leader>R", desc = "+REST" },
			{ mode = { "n", "x" }, keys = "<Leader>s", desc = "+Search" },
			{ mode = { "n", "x" }, keys = "<Leader>t", desc = "+Toggle" },
			{ mode = { "n", "x" }, keys = "<Leader>y", desc = "+Yank" },
			{ mode = { "n", "x" }, keys = "<Leader><Tab>", desc = "+Tabs" },
		},
	})
end)
