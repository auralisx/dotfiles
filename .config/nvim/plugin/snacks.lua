vim.pack.add({
	"https://github.com/folke/snacks.nvim",
})

require("snacks").setup({
	bigfile = { enabled = true }, -- degrade gracefully on huge files
	gh = { enabled = true }, -- GitHub issues / PRs (requires `gh auth login`)
	image = { enabled = true },
	indent = { enabled = true },
	input = { enabled = true }, -- nicer vim.ui.input (rename prompts etc.)
	notifier = {
		enabled = true,
		timeout = 3000,
	},
	picker = { enabled = true },
	quickfile = { enabled = true }, -- render `nvim file` before plugins load
	scope = { enabled = true }, -- `ii` / `ai` textobjects, `[i` / `]i` jumps
	statuscolumn = { enabled = true },
	words = { enabled = true }, -- auto-highlight LSP references, jump with ]r / [r
})

local keys = require("features.keys")
local git_root = require("features.git_root")
keys.group("<Leader>b", "+Buffer")
keys.group("<Leader>f", "+Find")
keys.group("<Leader>g", "+Git")
keys.group("<Leader>n", "+Notifications")
keys.group("<Leader>s", "+Search")
keys.group("<Leader>t", "+Toggle")
keys.group("<Leader>c", "+Code")

keys.set({
	-- Top Pickers
	{
		"<leader><space>",
		function()
			Snacks.picker.smart()
		end,
		desc = "Smart Find Files",
	},
	{
		"<leader>,",
		function()
			Snacks.picker.buffers()
		end,
		desc = "Buffers",
	},
	{
		"<leader>/",
		function()
			Snacks.picker.grep()
		end,
		desc = "Grep",
	},
	{
		"<leader>:",
		function()
			Snacks.picker.command_history()
		end,
		desc = "Command History",
	},
	-- find
	{
		"<leader>fc",
		function()
			Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
		end,
		desc = "Find Config File",
	},
	{
		"<leader>ff",
		function()
			Snacks.picker.files()
		end,
		desc = "Find Files",
	},
	{
		"<leader>fg",
		function()
			Snacks.picker.git_files()
		end,
		desc = "Find Git Files",
	},
	{
		"<leader>fp",
		function()
			Snacks.picker.projects()
		end,
		desc = "Projects",
	},
	{
		"<leader>fr",
		function()
			Snacks.picker.recent()
		end,
		desc = "Recent",
	},
	-- git
	{
		"<leader>gl",
		function()
			git_root.with(Snacks.picker.git_log)
		end,
		desc = "Git Log",
	},
	{
		"<leader>gL",
		function()
			Snacks.picker.git_log_line()
		end,
		desc = "Git Log Line",
	},
	{
		"<leader>gs",
		function()
			git_root.with(Snacks.picker.git_status)
		end,
		desc = "Git Status",
	},
	{
		"<leader>gd",
		function()
			git_root.with(Snacks.picker.git_diff)
		end,
		desc = "Git Diff (Hunks)",
	},
	{
		"<leader>gf",
		function()
			Snacks.picker.git_log_file()
		end,
		desc = "Git Log File",
	},
	{
		"<leader>gB",
		function()
			Snacks.gitbrowse()
		end,
		desc = "Git Browse",
		mode = { "n", "v" },
	},
	{
		"<leader>gg",
		function()
			git_root.with(Snacks.lazygit)
		end,
		desc = "Lazygit",
	},
	-- gh
	{
		"<leader>gi",
		function()
			Snacks.picker.gh_issue()
		end,
		desc = "GitHub Issues",
	},
	{
		"<leader>gp",
		function()
			Snacks.picker.gh_pr()
		end,
		desc = "GitHub Pull Requests",
	},
	-- Grep
	{
		"<leader>sb",
		function()
			Snacks.picker.grep_buffers()
		end,
		desc = "Grep Open Buffers",
	},
	{
		"<leader>sw",
		function()
			Snacks.picker.grep_word()
		end,
		desc = "Visual selection or word",
		mode = { "n", "x" },
	},
	-- search
	{
		"<leader>sd",
		function()
			Snacks.picker.diagnostics()
		end,
		desc = "Diagnostics",
	},
	{
		"<leader>sD",
		function()
			Snacks.picker.diagnostics_buffer()
		end,
		desc = "Buffer Diagnostics",
	},
	{
		"<leader>sh",
		function()
			Snacks.picker.help()
		end,
		desc = "Help Pages",
	},
	{
		"<leader>si",
		function()
			Snacks.picker.icons()
		end,
		desc = "Icons",
	},
	{
		"<leader>sk",
		function()
			Snacks.picker.keymaps()
		end,
		desc = "Keymaps",
	},
	{
		"<leader>sl",
		function()
			Snacks.picker.lines()
		end,
		desc = "Buffer Lines",
	},
	{
		"<leader>sR",
		function()
			Snacks.picker.resume()
		end,
		desc = "Resume Last Picker",
	},
	{
		"<leader>ss",
		function()
			Snacks.picker.lsp_symbols()
		end,
		desc = "LSP Symbols",
	},
	{
		"<leader>sS",
		function()
			Snacks.picker.lsp_workspace_symbols()
		end,
		desc = "LSP Workspace Symbols",
	},
	-- Buffer
	{
		"<leader>bd",
		function()
			Snacks.bufdelete()
		end,
		desc = "Delete Buffer",
	},
	{
		"<leader>bx",
		function()
			Snacks.bufdelete.all()
		end,
		desc = "Delete All Buffers",
	},
	{
		"<leader>bc",
		function()
			Snacks.bufdelete.other()
		end,
		desc = "Delete Other Buffers",
	},
	-- Terminal
	{
		"<C-/>",
		function()
			Snacks.terminal()
		end,
		desc = "Toggle Terminal",
	},
	{
		"<C-_>",
		function()
			Snacks.terminal()
		end,
		desc = "Toggle Terminal",
	},
	{ "<C-/>", "<cmd>close<cr>", mode = "t", desc = "Hide terminal" },
	{ "<C-_>", "<cmd>close<cr>", mode = "t", desc = "Hide terminal" },
	-- Notifications
	{
		"<leader>nn",
		function()
			Snacks.picker.notifications()
		end,
		desc = "Notification History",
	},
	{
		"<leader>nd",
		function()
			Snacks.notifier.hide()
		end,
		desc = "Dismiss All Notifications",
	},
})

-- Toggles (under <leader>t; <leader>u is the undotree)
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>ts")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>tW")
Snacks.toggle.diagnostics():map("<leader>td")
Snacks.toggle.indent():map("<leader>ti")
Snacks.toggle.inlay_hints():map("<leader>th")

-- Debug helpers: `dd(some_table)` pretty-prints, `bt()` prints a backtrace
_G.dd = function(...)
	Snacks.debug.inspect(...)
end
_G.bt = function()
	Snacks.debug.backtrace()
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("SK_LspKeys", { clear = true }),
	callback = function(args)
		keys.set({
			{
				"gd",
				function()
					Snacks.picker.lsp_definitions()
				end,
				desc = "Goto Definition",
			},
			{
				"gD",
				function()
					Snacks.picker.lsp_declarations()
				end,
				desc = "Goto Declaration",
			},
			{
				"grr",
				function()
					Snacks.picker.lsp_references()
				end,
				desc = "References",
			},
			{
				"gri",
				function()
					Snacks.picker.lsp_implementations()
				end,
				desc = "Goto Implementation",
			},
			{
				"grt",
				function()
					Snacks.picker.lsp_type_definitions()
				end,
				desc = "Goto Type Definition",
			},
			{
				"<leader>ci",
				function()
					Snacks.picker.lsp_incoming_calls()
				end,
				desc = "Calls Incoming",
			},
			{
				"<leader>co",
				function()
					Snacks.picker.lsp_outgoing_calls()
				end,
				desc = "Calls Outgoing",
			},
			{
				"<leader>cR",
				function()
					Snacks.rename.rename_file()
				end,
				desc = "Rename File (LSP aware)",
			},
			{
				"]r",
				function()
					Snacks.words.jump(vim.v.count1)
				end,
				desc = "Next Reference",
			},
			{
				"[r",
				function()
					Snacks.words.jump(-vim.v.count1)
				end,
				desc = "Prev Reference",
			},
		}, { buffer = args.buf })
	end,
})
