vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/b0o/SchemaStore.nvim",
	"https://github.com/rachartier/tiny-code-action.nvim",
})

local keys = require("features.keys")
keys.group("<Leader>c", "+Code")

vim.schedule(function()
	-- Per-server settings must be registered BEFORE mason-lspconfig enables servers.
	vim.lsp.config("lua_ls", {
		settings = {
			Lua = {
				runtime = { version = "LuaJIT" },
				workspace = {
					checkThirdParty = false,
					library = { vim.env.VIMRUNTIME },
				},
				diagnostics = { globals = { "Snacks" } },
			},
		},
	})

	vim.lsp.config("jsonls", {
		settings = {
			json = {
				schemas = require("schemastore").json.schemas(),
				validate = { enable = true },
			},
		},
	})

	vim.lsp.config("yamlls", {
		settings = {
			yaml = {
				-- disable the built-in schema store; SchemaStore.nvim supplies the schemas
				schemaStore = { enable = false, url = "" },
				schemas = require("schemastore").yaml.schemas(),
			},
		},
	})

	require("mason").setup()

  vim.lsp.config("*", {
		capabilities = require("blink.cmp").get_lsp_capabilities(),
	})

	-- automatic_enable (default) enables every server installed through mason
	require("mason-lspconfig").setup()
	vim.lsp.enable("rust_analyzer")

	require("mason-tool-installer").setup({
		ensure_installed = {
			-- language servers
			"lua_ls",
			"phpantom_lsp",
			"html-lsp",
			"css-lsp",
			"biome",
			"ruff",
			"ty",
			"markdown-oxide",
			"bash-language-server",
			"json-lsp",
			"yaml-language-server",
			-- formatters
			"stylua",
			"php-cs-fixer",
			"prettierd",
			"shfmt",
			"blade-formatter",
			"sql-formatter",
		},
	})
end)

local tiny_configured = false

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("SK_LspKeys", { clear = true }),
	callback = function(args)
		keys.set({
			{
				"<leader>ca",
				function()
					local tca = require("tiny-code-action")
					if not tiny_configured then
						tca.setup({ picker = "snacks" })
						tiny_configured = true
					end
					tca.code_action()
				end,
				mode = { "n", "x" },
				desc = "Code action",
			},
			{
				"<leader>cR",
				function()
					Snacks.rename.rename_file()
				end,
				desc = "Rename File (LSP aware)",
			},
			{
				"]]",
				function()
					Snacks.words.jump(vim.v.count1)
				end,
				desc = "Next Reference",
			},
			{
				"[[",
				function()
					Snacks.words.jump(-vim.v.count1)
				end,
				desc = "Prev Reference",
			},
		}, { buffer = args.buf })
	end,
})
