vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/b0o/SchemaStore.nvim",
	"https://github.com/rachartier/tiny-code-action.nvim",
})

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
	-- automatic_enable (default) enables every server installed through mason
	require("mason-lspconfig").setup()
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

vim.api.nvim_create_autocmd("InsertEnter", {
	once = true,
	callback = function()
		local function code_action()
			require("tiny-code-action").code_action()
		end
		vim.keymap.set({ "n", "x" }, "<leader>ca", code_action, { desc = "Code action" })
	end,
})
