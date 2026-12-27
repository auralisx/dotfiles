vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

vim.schedule(function()
	require("conform").setup({
		formatters = {
			biome = {
				-- Biome's HTML formatter is experimental and off by default
				append_args = function(_, ctx)
					return vim.bo[ctx.buf].filetype == "html" and { "--html-formatter-enabled=true" } or {}
				end,
			},
		},
		formatters_by_ft = {
			lua = { "stylua" },
			python = {
				-- To fix auto-fixable lint errors.
				"ruff_fix",
				-- To organize the imports.
				"ruff_organize_imports",
				-- To run the Ruff formatter.
				"ruff_format",
			},
			rust = { "rustfmt" },
			json = { "biome", "prettierd", stop_after_first = true },
			html = { "biome" },
			css = { "biome" },
			scss = { "biome" },
			yaml = { "biome" },
			jsonc = { "biome", "prettierd", stop_after_first = true },
			javascript = { "biome", "prettierd", stop_after_first = true },
			javascriptreact = { "biome", "prettierd", stop_after_first = true },
			typescript = { "biome", "prettierd", stop_after_first = true },
			typescriptreact = { "biome", "prettierd", stop_after_first = true },
			php = { "php_cs_fixer" },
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

	vim.keymap.set({ "n", "x" }, "<leader>cf", function()
		require("conform").format({ async = true, lsp_format = "fallback" })
	end, { desc = "Format buffer or selection" })
end)
