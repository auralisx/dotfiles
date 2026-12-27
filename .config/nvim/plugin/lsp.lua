vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
})

vim.schedule(function()
	vim.lsp.config("*", {
		capabilities = require("blink.cmp").get_lsp_capabilities(),
	})

	vim.lsp.enable({
		"biome",
		"cssls",
		"html",
		"lua_ls",
		"markdown_oxide",
		"phpantom_lsp",
		"ruff",
		"rust_analyzer",
		"tsc",
		"ty",
	})
end)
