vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("Blink-Build", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
    if name == "blink.cmp" and (kind == "install" or kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("blink.cmp")
			end
			require("blink.cmp").build():pwait()
		end
	end,
})

vim.pack.add({
	"https://github.com/saghen/blink.lib",
	"https://github.com/saghen/blink.cmp",
	"https://github.com/rafamadriz/friendly-snippets",
})

-- require("blink.cmp").build():pwait()

vim.schedule(function()
	local blink = require("blink.cmp")
	if not blink.library_available() then
		blink.build():pwait()
	end

	blink.setup({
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
			providers = {
				lsp = {
					score_offset = 90,
				},
			},
		},
		cmdline = {
			keymap = { preset = "inherit" },
			completion = { menu = { auto_show = true } },
		},
	})
end)
