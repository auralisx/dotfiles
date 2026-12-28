local M = {}

local root_helper = require("features.root")

local cache = {} -- per-buffer project, path, and lsp strings

-- Wrap text in a statusline highlight group
function M.hl(group, text)
	if not text or text == "" then
		return ""
	end
	return string.format("%%#%s#%s%%*", group, text)
end

-- Escape "%" in names (files, folders, branches) so it isn't read as a statusline code
function M.escape(text)
	return (text:gsub("%%", "%%%%"))
end

-- Extension hooks for other plugins/modules (e.g. git branch).
-- "left" is shown after the file info, "right" before the diagnostics.
M.sections = {
	left = {},
	right = {},
}

function M.register(section, fn)
	if M.sections[section] then
		table.insert(M.sections[section], fn)
	end
end

local function render_section(section)
	local parts = {}
	for _, fn in ipairs(section) do
		local ok, value = pcall(fn)
		if ok and value and value ~= "" then
			table.insert(parts, value)
		end
	end
	return table.concat(parts, "  ")
end

-- Format file path relative to project root, truncated to the last `depth` segments
local function get_path(buf, root, depth)
	local file = vim.api.nvim_buf_get_name(buf)
	if file == "" then
		return ""
	end
	if vim.startswith(file, "term://") then
		return "terminal"
	end

	if not root then
		return vim.fn.fnamemodify(file, ":~:.")
	end

	local relative = vim.fs.relpath(root, file) or file
	local parts = vim.split(relative, "/", { plain = true })
	if #parts <= depth then
		return relative
	end

	return "…/" .. table.concat(vim.list_slice(parts, #parts - depth + 1), "/")
end

-- Format active LSP client label (e.g. "lua_ls" or "lua_ls+1")
local function get_lsp(buf)
	local clients = vim.lsp.get_clients({ bufnr = buf })
	if #clients == 0 then
		return ""
	end

	local primary = clients[1].name
	if #clients == 1 then
		return "  " .. primary
	end

	return string.format("  %s+%d", primary, #clients - 1)
end

-- Path with a file or folder icon. The project root shows no path, as its name is already shown.
local function get_label(buf, root)
	local path = get_path(buf, root, 3)
	if path == "" or path == "." then
		return ""
	end
	if vim.bo[buf].filetype == "directory" then
		return "󰝰 " .. M.escape((path:gsub("/$", ""))) .. "/"
	end
	return "󰈙 " .. M.escape(path)
end

-- Recompute and store expensive per-buffer fields so render() stays cheap
local function update_buf(buf)
	local root = root_helper.get(buf)
	local entry = {
		project = root and ("󰉋 " .. M.escape(vim.fs.basename(root))) or "",
		path = get_label(buf, root),
		lsp = get_lsp(buf),
	}
	cache[buf] = entry
	return entry
end

-- Join non-empty strings with `sep`
local function combine(parts, sep)
	local result = {}
	for _, item in ipairs(parts) do
		if item and item ~= "" then
			table.insert(result, item)
		end
	end
	return table.concat(result, sep or "  ")
end

function M.render()
	local buf = vim.api.nvim_get_current_buf()
	local info = cache[buf] or update_buf(buf)

	local left = combine({
		M.hl("Function", info.project),
		M.hl("StatusLine", info.path),
		vim.bo.modified and M.hl("Error", "● UNSAVED") or "",
		vim.bo.readonly and M.hl("DiagnosticError", "󰌾") or "",
	})

	local right = combine({
		vim.ui.progress_status(),
		vim.diagnostic.status(),
		M.hl("Character", info.lsp),
		M.hl("Type", "%y"),
		M.hl("StatusLine", "%l:%c"),
		M.hl("Comment", "%P"),
	})

	return combine({
		left,
		render_section(M.sections.left),
		"%=",
		render_section(M.sections.right),
		right,
	})
end

function M.setup()
	_G.CoreStatusline = M.render
	vim.opt.statusline = "%!v:lua.CoreStatusline()"

	local group = vim.api.nvim_create_augroup("StatuslineRefresh", { clear = true })

	vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost" }, {
		group = group,
		callback = function(args)
			update_buf(args.buf)
			vim.cmd.redrawstatus()
		end,
	})

	-- Deferred so detaching clients are already removed from vim.lsp.get_clients()
	vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
		group = group,
		callback = function(args)
			vim.schedule(function()
				if not vim.api.nvim_buf_is_valid(args.buf) then
					return
				end
				if cache[args.buf] then
					cache[args.buf].lsp = get_lsp(args.buf)
				end
				vim.cmd.redrawstatus()
			end)
		end,
	})

	-- Invalidate all cached relative paths on cwd change
	vim.api.nvim_create_autocmd("DirChanged", {
		group = group,
		callback = function()
			cache = {}
			vim.cmd.redrawstatus()
		end,
	})

	-- Prevent cache from growing for closed buffers
	vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
		group = group,
		callback = function(args)
			cache[args.buf] = nil
		end,
	})

	vim.api.nvim_create_autocmd("DiagnosticChanged", {
		group = group,
		callback = function()
			vim.cmd.redrawstatus()
		end,
	})
end

return M
