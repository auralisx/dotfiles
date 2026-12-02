vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

vim.schedule(function()
	require("conform").setup({
		formatters_by_ft = {
			lua = { "stylua" },
			python = {
				-- To fix auto-fixable lint errors.
				"ruff_fix",
				-- To run the Ruff formatter.
				"ruff_format",
				-- To organize the imports.
				"ruff_organize_imports",
			},
			rust = { "rustfmt" },
			sql = { "sql_formatter" },
			json = { "biome", "prettierd", stop_after_first = true },
			html = { "prettierd" },
			css = { "prettierd" },
			scss = { "prettierd" },
			yaml = { "prettierd" },
			jsonc = { "biome", "prettierd", stop_after_first = true },
			javascript = { "biome", "prettierd", stop_after_first = true },
			javascriptreact = { "biome", "prettierd", stop_after_first = true },
			typescript = { "biome", "prettierd", stop_after_first = true },
			typescriptreact = { "biome", "prettierd", stop_after_first = true },
			blade = { "blade_formatter" },
			php = { "php_cs_fixer" },
			sh = { "shfmt" },
		},
		-- format_on_save = {
		-- 	lsp_format = "fallback",
		-- 	timeout_ms = 500,
		-- },
		format_on_save = function(bufnr)
			if vim.b[bufnr].skip_format then
				return
			end
			return {
				lsp_format = "fallback",
				timeout_ms = 500,
			}
		end,
	})

	vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
end)
