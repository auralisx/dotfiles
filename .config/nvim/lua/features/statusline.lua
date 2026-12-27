local M = {}

local root_helper = require("features.root")

local cache = {} -- per-buffer project, path, and lsp strings
local styled = {} -- cached derived highlight groups for M.hl(..., opts)

-- Wrap text in a statusline highlight group.
-- Optional `opts`: { bold, italic, underline, bg } (cached until ColorScheme).
function M.hl(group, text, opts)
	if not text or text == "" then
		return ""
	end

	if not opts then
		return string.format("%%#%s#%s%%*", group, text)
	end

	local key = table.concat({
		group,
		opts.bold and "b" or "",
		opts.italic and "i" or "",
		opts.underline and "u" or "",
		opts.bg or "",
	}, "_")

	if not styled[key] then
		local base = vim.api.nvim_get_hl(0, { name = group, link = false })
		local name = "SKSL_" .. key:gsub("[^%w_]", "_")
		vim.api.nvim_set_hl(0, name, {
			fg = base.fg,
			bg = opts.bg or base.bg,
			bold = opts.bold,
			italic = opts.italic,
			underline = opts.underline,
		})
		styled[key] = name
	end

	return string.format("%%#%s#%s%%*", styled[key], text)
end

-- Extension hooks for other plugins/modules (e.g. git branch)
M.sections = {
	left = {},
	center_left = {},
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
		return " " .. primary
	end

	return string.format(" %s+%d", primary, #clients - 1)
end

-- Recompute and store expensive per-buffer fields so render() stays cheap
local function update_buf(buf)
	local root = root_helper.get(buf)
	local entry = {
		project = root and ("󰉋 " .. vim.fs.basename(root)) or "",
		path = get_path(buf, root, 3),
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

	local flags = (vim.bo.modified and M.hl("Error", "● UNSAVED") or "")
		.. (vim.bo.readonly and M.hl("DiagnosticError", "󰌾") or "")

	local left = combine({
		M.hl("Function", info.project),
		info.path ~= "" and M.hl("StatusLine", "󰈙 " .. info.path) or "",
		flags,
		vim.diagnostic.status(),
		vim.ui.progress_status(),
	})

	local right = combine({
		M.hl("DiagnosticInfo", info.lsp),
		M.hl("Type", "%y"),
		M.hl("StatusLine", "%l:%c"),
		M.hl("Comment", "%P"),
	})

	return combine({
		render_section(M.sections.left),
		left,
		render_section(M.sections.center_left),
		"%=",
		render_section(M.sections.right),
		right,
	}, " ")
end

function M.setup()
	_G.CoreStatusline = M.render
	vim.opt.statusline = "%!v:lua.CoreStatusline()"

	local group = vim.api.nvim_create_augroup("StatuslineRefresh", { clear = true })

	-- Rebuild styled highlight groups against the new colorscheme
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = function()
			styled = {}
			vim.cmd.redrawstatus()
		end,
	})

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
