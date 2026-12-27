local function augroup(name)
	return vim.api.nvim_create_augroup("SK_" .. name, { clear = true })
end

-- BUFFER & FILE BEHAVIOR
local buffer_group = augroup("buffer_behavior")

-- Autosave on focus/buffer change (Zed-style).
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
	group = buffer_group,
	callback = function(args)
		local buf = args.buf
		if vim.bo[buf].modified and vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
			vim.b[buf].skip_format = true
			pcall(vim.api.nvim_buf_call, buf, function()
				vim.cmd("silent! update")
			end)
			vim.b[buf].skip_format = nil
		end
	end,
	desc = "Autosave on focus or buffer change (without formatting)",
})

-- Neovim 0.13 uses OS file-watchers for autoread on local files; keep checktime
-- as a fallback for network filesystems / edge cases.
vim.api.nvim_create_autocmd({ "FocusGained", "TermLeave" }, {
	group = buffer_group,
	callback = function()
		if vim.fn.getcmdwintype() == "" then
			vim.cmd("checktime")
		end
	end,
	desc = "Fallback checktime for external file changes",
})

-- Open help in vertical split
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
		-- Don't override an explicit line jump (e.g. `nvim +50 file`)
		if vim.fn.line(".") > 1 then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			vim.api.nvim_win_set_cursor(0, mark)
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(args.buf) and vim.api.nvim_get_current_buf() == args.buf then
					vim.cmd("normal! zz")
				end
			end)
		end
	end,
	desc = "Restore last cursor position",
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
	desc = "Create missing parent directories on save",
})

-- UI & APPEARANCE
local ui_group = augroup("ui_tweaks")

-- Highlight on yank and put (TextPutPost is built into 0.13)
vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
	group = ui_group,
	callback = function()
		vim.hl.hl_op()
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

local dir_ns = vim.api.nvim_create_namespace("SK_DirIcons")
local DIR_MIN_WIDTH = 20
local DIR_MAX_WIDTH = 45
local SIDEBAR_RESTORE_OPTS = { "number", "relativenumber", "signcolumn", "statuscolumn", "foldcolumn", "wrap" }

local function set_sidebar_opts(win)
	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].signcolumn = "no"
	vim.wo[win].statuscolumn = ""
	vim.wo[win].foldcolumn = "0"
	vim.wo[win].wrap = false
	vim.wo[win].winfixwidth = true
	vim.wo[win].cursorline = true
end

local function restore_editor_opts(win)
	vim.w[win].sk_dir_sidebar = nil
	vim.w[win].sk_dir_origin = nil
	for _, opt in ipairs(SIDEBAR_RESTORE_OPTS) do
		vim.wo[win][opt] = vim.api.nvim_get_option_value(opt, { scope = "global" })
	end
	vim.wo[win].winfixwidth = false
end

local function find_sidebar_win()
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.w[win].sk_dir_sidebar then
			return win
		end
	end
end

local function find_editor_win(side_win)
	local origin = vim.w[side_win].sk_dir_origin
	if origin and vim.api.nvim_win_is_valid(origin) and origin ~= side_win and not vim.w[origin].sk_dir_sidebar then
		if vim.api.nvim_win_get_config(origin).relative == "" then
			return origin
		end
	end
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if win ~= side_win and not vim.w[win].sk_dir_sidebar and vim.api.nvim_win_get_config(win).relative == "" then
			return win
		end
	end
end

local function open_dir_entry(buf, split_cmd)
	local win = vim.api.nvim_get_current_win()
	local line = vim.api.nvim_get_current_line()
	if line == "" then
		return
	end

	local target = vim.fs.joinpath(vim.api.nvim_buf_get_name(buf), line)
	local is_dir = line:sub(-1) == "/" or vim.fn.isdirectory(target) == 1

	if not vim.w[win].sk_dir_sidebar or (is_dir and not split_cmd) then
		vim.cmd((split_cmd or "edit") .. " " .. vim.fn.fnameescape(target))
		return
	end

	local editor = find_editor_win(win)
	if editor then
		vim.api.nvim_set_current_win(editor)
		if split_cmd then
			vim.cmd(split_cmd)
		end
	else
		vim.cmd("leftabove vsplit")
		restore_editor_opts(vim.api.nvim_get_current_win())
	end

	vim.cmd("edit " .. vim.fn.fnameescape(target))
end

local function toggle_dir_sidebar()
	local side_win = find_sidebar_win()
	if side_win then
		if #vim.api.nvim_list_wins() > 1 then
			vim.api.nvim_win_close(side_win, true)
		end
		return
	end

	local origin = vim.api.nvim_get_current_win()
	local dir = (vim.bo.buftype == "" and vim.fn.expand("%:p") ~= "") and vim.fn.expand("%:p:h") or vim.fn.getcwd()

	vim.cmd("botright vsplit")
	local win = vim.api.nvim_get_current_win()
	vim.w[win].sk_dir_sidebar = true
	vim.w[win].sk_dir_origin = origin
	set_sidebar_opts(win)

	vim.cmd("edit " .. vim.fn.fnameescape(dir))
end

vim.keymap.set("n", "<leader>e", toggle_dir_sidebar, { desc = "Toggle directory sidebar" })

vim.api.nvim_create_autocmd("BufWinEnter", {
	group = special_group,
	callback = function(args)
		local win = vim.api.nvim_get_current_win()
		if not vim.w[win].sk_dir_sidebar then
			return
		end
		local name = vim.api.nvim_buf_get_name(args.buf)
		if name ~= "" and vim.fn.isdirectory(name) == 1 then
			return
		end
		if vim.bo[args.buf].buftype == "" and vim.bo[args.buf].filetype ~= "directory" then
			restore_editor_opts(win)
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "directory",
	group = special_group,
	callback = function(args)
		local buf = args.buf
		vim.bo[buf].buflisted = false
		vim.bo[buf].bufhidden = "delete"

		vim.keymap.set("n", "q", function()
			local win = vim.api.nvim_get_current_win()
			if vim.w[win].sk_dir_sidebar then
				if #vim.api.nvim_list_wins() > 1 then
					vim.api.nvim_win_close(win, true)
				end
			elseif vim.fn.bufnr("#") > 0 then
				vim.cmd("b#")
			end
		end, { buffer = buf, silent = true, desc = "Close directory view" })

		vim.keymap.set("n", "<Plug>(nvim-dir-open)", function()
			open_dir_entry(buf)
		end, { buffer = buf, silent = true })

		vim.keymap.set("n", "<Plug>(nvim-dir-vsplit)", function()
			open_dir_entry(buf, "vsplit")
		end, { buffer = buf, silent = true })

		vim.keymap.set("n", "<Plug>(nvim-dir-split)", function()
			open_dir_entry(buf, "split")
		end, { buffer = buf, silent = true })
	end,
})

vim.api.nvim_create_autocmd("User", {
	pattern = "DirReadPost",
	group = special_group,
	callback = function(args)
		local buf = args.buf
		if not vim.api.nvim_buf_is_valid(buf) then
			return
		end

		vim.api.nvim_buf_clear_namespace(buf, dir_ns, 0, -1)
		local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, true)
		local max_w = 0

		if #lines == 1 and lines[1] == "" then
			vim.api.nvim_buf_set_extmark(buf, dir_ns, 0, 0, {
				virt_text = { { "<empty>", "Comment" } },
				virt_text_pos = "inline",
			})
		else
			for i, name in ipairs(lines) do
				max_w = math.max(max_w, vim.fn.strdisplaywidth(name))
				if MiniIcons then
					local is_dir = name:sub(-1) == "/"
					local icon, hl = MiniIcons.get(is_dir and "directory" or "file", is_dir and name:sub(1, -2) or name)
					vim.api.nvim_buf_set_extmark(buf, dir_ns, i - 1, 0, {
						virt_text = { { icon .. " ", hl } },
						virt_text_pos = "inline",
					})
				end
			end
		end

		local win = vim.fn.bufwinid(buf)
		if win ~= -1 and vim.w[win].sk_dir_sidebar then
			local width = math.min(math.max(max_w + 4, DIR_MIN_WIDTH), DIR_MAX_WIDTH)
			pcall(vim.api.nvim_win_set_width, win, width)
		end
	end,
})

vim.api.nvim_create_autocmd("TermOpen", {
	group = special_group,
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.cmd("startinsert")
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "nvim-undotree",
	group = special_group,
	callback = function()
		vim.wo.number = false
		vim.wo.relativenumber = false
		vim.keymap.set("n", "q", ":q<CR>", { buffer = true })
	end,
})

-- LANGUAGE SPECIFIC
local lang_group = augroup("language_settings")

-- Disable diagnostics in node_modules
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	group = lang_group,
	pattern = "*/node_modules/*",
	callback = function()
		vim.diagnostic.enable(false, { bufnr = 0 })
	end,
})

-- Syntax highlighting for dotenv files
vim.filetype.add({
	filename = { [".env"] = "dosini" },
	pattern = { [".*/%.env%..*"] = "dosini" },
})

-- 4-space indentation (WordPress keeps hard tabs)
vim.api.nvim_create_autocmd("FileType", {
	group = lang_group,
	pattern = { "php", "rust" },
	callback = function(args)
		local indent = 4
		vim.opt_local.tabstop = indent
		vim.opt_local.shiftwidth = indent
		vim.opt_local.softtabstop = indent

		if args.match == "php" and vim.fs.root(args.buf, { "wp-config.php", "wp-load.php" }) then
			vim.opt_local.expandtab = false
		end
	end,
	desc = "Use 4-space indentation for php and rust",
})

-- Treat '-' as part of a word only in filetypes where hyphenated names are normal
vim.api.nvim_create_autocmd("FileType", {
	group = lang_group,
	pattern = { "css", "html", "json", "jsonc", "markdown", "scss", "sh", "yaml" },
	callback = function()
		vim.opt_local.iskeyword:append("-")
	end,
	desc = "Append '-' to iskeyword for hyphen-friendly filetypes",
})

-- Wrap and spellcheck prose filetypes
vim.api.nvim_create_autocmd("FileType", {
	group = lang_group,
	pattern = { "gitcommit", "markdown", "plaintex", "text", "typst" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
	desc = "Enable wrap and spell for prose filetypes",
})
