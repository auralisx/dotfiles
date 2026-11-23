vim.pack.add({
	"https://github.com/saghen/blink.lib",
	"https://github.com/saghen/blink.cmp",
	"https://github.com/mikavilpas/blink-ripgrep.nvim",
	"https://github.com/rafamadriz/friendly-snippets",
})

require("blink.cmp").build():pwait()

vim.schedule(function()
	require("blink.cmp").setup({
		keymap = {
			preset = "default",
		},
		completion = {
			ghost_text = {
				enabled = true,
			},
			menu = {
				auto_show = true,
				draw = {
					treesitter = { "lsp" },
					columns = {
						{ "label", "label_description", gap = 1 },
						{ "kind_icon", "kind" },
					},
				},
			},
			documentation = { auto_show = true },
		},
		signature = { enabled = true },
		fuzzy = { implementation = "rust" },
		sources = {
			default = {
				"lsp",
				"path",
				"snippets",
				"buffer",
			},
			per_filetype = {
				sql = { "lsp", "snippets", "buffer" },
				markdown = { "lsp", "path", "snippets", "buffer", "ripgrep" },
				text = { "path", "buffer", "ripgrep" },
				gitcommit = { "buffer", "ripgrep" },
			},
			providers = {
				lsp = {
					score_offset = 90,
				},
				ripgrep = {
					module = "blink-ripgrep",
					name = "Ripgrep",
					opts = {
						prefix_min_len = 3,
						backend = {
							use = "gitgrep-or-ripgrep",
						},
					},
				},
			},
		},
		cmdline = {
			keymap = { preset = "inherit" },
			completion = { menu = { auto_show = true } },
		},
	})
end)
