local function augroup(name)
	return vim.api.nvim_create_augroup("SK_" .. name, { clear = true })
end

-- BUFFER & FILE BEHAVIOR
local buffer_group = augroup("buffer_behavior")

-- Autosave on focus/buffer change (Zed-style).
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
	group = buffer_group,
	callback = function()
		if vim.bo.modified and vim.bo.buftype == "" and vim.fn.expand("%") ~= "" then
			vim.cmd("silent! update | redraw")
		end
	end,
	desc = "Autosave on focus or buffer change",
})

-- Pick up changes made outside Neovim (autoread only works after a checktime)
vim.api.nvim_create_autocmd({ "FocusGained", "TermLeave" }, {
	group = buffer_group,
	callback = function()
		if vim.fn.getcmdwintype() == "" then
			vim.cmd("checktime")
		end
	end,
	desc = "Reload buffers changed outside Neovim",
})

-- open help in vertical split
vim.api.nvim_create_autocmd("FileType", {
	group = buffer_group,
	pattern = "help",
	command = "wincmd L",
	desc = "Open help in vertical split",
})

-- Return to last edit position
vim.api.nvim_create_autocmd("BufReadPost", {
	group = buffer_group,
	callback = function(args)
		local ft = vim.bo[args.buf].filetype
		if ft == "gitcommit" or ft == "gitrebase" then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			vim.api.nvim_win_set_cursor(0, mark)
			-- defer centering slightly so it's applied after render
			vim.schedule(function()
				vim.cmd("normal! zz")
			end)
		end
	end,
})

-- Auto-create parent directories
vim.api.nvim_create_autocmd("BufWritePre", {
	group = buffer_group,
	callback = function(event)
		if event.match:match("^%w%w+:[\\/][\\/]") then
			return
		end
		local file = vim.uv.fs_realpath(event.match) or event.match
		local dir = vim.fn.fnamemodify(file, ":p:h")
		vim.fn.mkdir(dir, "p")
	end,
})

-- UI & APPEARANCE
local ui_group = augroup("ui_tweaks")

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	group = ui_group,
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Resize splits evenly on terminal resize
vim.api.nvim_create_autocmd("VimResized", {
	group = ui_group,
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

-- Dynamic Relative Numbers (Zed-style)
-- Shows relative numbers in normal mode, absolute in insert/unfocused
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "WinEnter" }, {
	group = ui_group,
	callback = function()
		-- only touch normal file windows; terminals, pickers, undotree etc. keep number = false
		if vim.wo.number and vim.bo.buftype == "" then
			vim.wo.relativenumber = true
		end
	end,
})
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "WinLeave" }, {
	group = ui_group,
	callback = function()
		vim.wo.relativenumber = false
	end,
})

-- TERMINAL & SPECIAL BUFFERS
local special_group = augroup("special_buffers")

-- Better Terminal defaults
vim.api.nvim_create_autocmd("TermOpen", {
	group = special_group,
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.cmd("startinsert") -- Auto-enter insert mode
	end,
})

-- Undotree settings
vim.api.nvim_create_autocmd("FileType", {
	pattern = "nvim-undotree",
	group = special_group,
	callback = function()
		vim.wo.number = false
		vim.wo.relativenumber = false
		vim.keymap.set("n", "q", ":q<CR>", { buffer = true })
	end,
})

-- LANGUAGE SPECIFIC (FileType)
local lang_group = augroup("language_settings")

-- Disable diagnostics in node_modules
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	group = lang_group,
	pattern = "*/node_modules/*",
	callback = function()
		vim.diagnostic.enable(false, { bufnr = 0 })
	end,
})

-- syntax highlighting for dotenv files (detected up front instead of re-setting filetype)
vim.filetype.add({
	filename = { [".env"] = "dosini" },
	pattern = { [".*/%.env%..*"] = "dosini" },
})

-- wrap and check for spell in text filetypes
-- (text, gitcommit and markdown are handled in after/ftplugin/)
vim.api.nvim_create_autocmd("FileType", {
	group = lang_group,
	pattern = { "plaintex", "typst" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- Fix conceallevel for json files
vim.api.nvim_create_autocmd({ "FileType" }, {
	group = lang_group,
	pattern = { "json", "jsonc", "json5" },
	callback = function()
		vim.opt_local.conceallevel = 0
	end,
})

-- Vim Pack
-- local pack_group = augroup("package_manager")
-- remove plugins from disk that are no longer in vim.pack.add() specs
vim.api.nvim_create_user_command("PackClean", function()
	local inactive = vim.iter(vim.pack.get())
		:filter(function(x)
			return not x.active
		end)
		:map(function(x)
			return x.spec.name
		end)
		:totable()
	if #inactive == 0 then
		vim.notify("No inactive plugins to remove", vim.log.levels.INFO)
		return
	end
	vim.pack.del(inactive)
	vim.notify("Removed: " .. table.concat(inactive, ", "), vim.log.levels.INFO)
end, { desc = "Remove plugins not in vim.pack.add() specs" })
