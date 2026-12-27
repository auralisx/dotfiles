local M = {}

local ns = vim.api.nvim_create_namespace("nvim.multicursor")
local last_pat = {}

local group = vim.api.nvim_create_augroup("SK_Multicursor", { clear = true })
vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
	group = group,
	callback = function(args)
		last_pat[args.buf] = nil
	end,
})

local function get_marks(buf)
	return vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, {})
end

local function has_cursor(buf, row, col)
	return #vim.api.nvim_buf_get_extmarks(buf, ns, { row, col }, { row, col }, {}) > 0
end

local function in_visual()
	local mode = vim.fn.mode()
	return mode == "v" or mode == "V" or mode == "\22"
end

-- True if the cursor sits at the start of a match for `pat`
local function on_match(pat)
	local cur = vim.api.nvim_win_get_cursor(0)
	local pos = vim.fn.searchpos(pat, "cnW")
	return pos[1] == cur[1] and pos[2] - 1 == cur[2]
end

-- Patterns use \C so "foo" never matches "Foo", regardless of 'ignorecase'
local function get_pattern_and_start()
	local mode = vim.fn.mode()
	if in_visual() then
		local s = vim.fn.getpos("v")
		local e = vim.fn.getpos(".")
		local sr, sc, er, ec = s[2], s[3], e[2], e[3]
		if sr > er or (sr == er and sc > ec) then
			sr, sc, er, ec = er, ec, sr, sc
		end

		local first_line = vim.api.nvim_buf_get_lines(0, sr - 1, sr, true)[1] or ""
		local last_line = vim.api.nvim_buf_get_lines(0, er - 1, er, true)[1] or ""
		if mode == "V" then
			sc = 1
			ec = #last_line
		else
			sc = math.min(sc, #first_line + 1)
			if ec <= #last_line then
				local char = vim.fn.strcharpart(last_line:sub(ec), 0, 1)
				ec = ec - 1 + #char
			else
				ec = #last_line
			end
		end

		local lines = vim.api.nvim_buf_get_text(0, sr - 1, sc - 1, er - 1, ec, {})
		local text = table.concat(lines, "\n")
		vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)

		if text == "" then
			return nil
		end
		local pat = "\\C\\V" .. vim.fn.escape(text, "\\"):gsub("\n", "\\n")
		return pat, sr - 1, sc - 1
	end

	local word = vim.fn.expand("<cword>")
	if word == "" then
		return nil
	end
	local pat = "\\C\\V\\<" .. vim.fn.escape(word, "\\") .. "\\>"
	local wstart = vim.fn.searchpos(pat, "bcWn")
	if wstart[1] > 0 then
		return pat, wstart[1] - 1, wstart[2] - 1
	end
	local pos = vim.api.nvim_win_get_cursor(0)
	return pat, pos[1] - 1, pos[2]
end

function M.add_next()
	local buf = vim.api.nvim_get_current_buf()
	local marks = get_marks(buf)
	local pat, start_r, start_c

	-- Continue the current session only if we are still on one of its matches;
	-- a new selection or a different word starts a new pattern.
	if #marks == 0 or not last_pat[buf] or in_visual() or not on_match(last_pat[buf]) then
		pat, start_r, start_c = get_pattern_and_start()
		if not pat then
			return
		end
		last_pat[buf] = pat
		vim.api.nvim_win_set_cursor(0, { start_r + 1, start_c })
	else
		pat = last_pat[buf]
	end

	local orig = vim.api.nvim_win_get_cursor(0)
	local wrapped = false
	local found_r, found_c

	while true do
		local lnum = vim.fn.search(pat, "W")
		if lnum == 0 then
			if wrapped then
				break
			end
			wrapped = true
			vim.api.nvim_win_set_cursor(0, { 1, 0 })
			lnum = vim.fn.search(pat, "cW")
			if lnum == 0 then
				break
			end
		end

		local pos = vim.api.nvim_win_get_cursor(0)
		local r, c = pos[1] - 1, pos[2]
		if wrapped and (pos[1] > orig[1] or (pos[1] == orig[1] and c >= orig[2])) then
			break
		end
		if not has_cursor(buf, r, c) then
			found_r, found_c = r, c
			break
		end
	end

	if not found_r then
		vim.api.nvim_win_set_cursor(0, orig)
		vim.notify("All matches selected", vim.log.levels.INFO, { title = "Multicursor" })
		return
	end

	if not has_cursor(buf, orig[1] - 1, orig[2]) then
		vim.api.nvim_buf_set_extmark(buf, ns, orig[1] - 1, orig[2], {})
	end
	vim.api.nvim_win_set_cursor(0, { found_r + 1, found_c })
end

function M.add_all()
	local buf = vim.api.nvim_get_current_buf()
	local pat, start_r, start_c = get_pattern_and_start()
	if not pat then
		return
	end

	last_pat[buf] = pat
	vim.api.nvim_win_set_cursor(0, { 1, 0 })

	local flags = "cW"
	while true do
		local lnum = vim.fn.search(pat, flags)
		if lnum == 0 then
			break
		end
		flags = "W"
		local pos = vim.api.nvim_win_get_cursor(0)
		local r, c = pos[1] - 1, pos[2]
		if not (r == start_r and c == start_c) and not has_cursor(buf, r, c) then
			vim.api.nvim_buf_set_extmark(buf, ns, r, c, {})
		end
	end

	vim.api.nvim_win_set_cursor(0, { start_r + 1, start_c })
end

function M.align()
	local buf = vim.api.nvim_get_current_buf()
	local marks = get_marks(buf)
	if #marks == 0 then
		return
	end

	local p = vim.api.nvim_win_get_cursor(0)
	local cursors = { { row = p[1] - 1, col = p[2], primary = true } }
	for _, m in ipairs(marks) do
		table.insert(cursors, { row = m[2], col = m[3], primary = false })
	end

	table.sort(cursors, function(a, b)
		return a.row < b.row or (a.row == b.row and a.col < b.col)
	end)

	local max_vcol = 0
	local target = {}
	local seen = {}
	for _, cur in ipairs(cursors) do
		if not seen[cur.row] then
			seen[cur.row] = true
			local line = vim.api.nvim_buf_get_lines(buf, cur.row, cur.row + 1, true)[1] or ""
			cur.vcol = vim.fn.strdisplaywidth(line:sub(1, cur.col))
			max_vcol = math.max(max_vcol, cur.vcol)
			table.insert(target, cur)
		end
	end

	vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

	local primary_pos = { p[1], p[2] }
	for _, cur in ipairs(target) do
		local pad = max_vcol - cur.vcol
		if pad > 0 then
			vim.api.nvim_buf_set_text(buf, cur.row, cur.col, cur.row, cur.col, { string.rep(" ", pad) })
			cur.col = cur.col + pad
		end
		if cur.primary then
			primary_pos = { cur.row + 1, cur.col }
		else
			vim.api.nvim_buf_set_extmark(buf, ns, cur.row, cur.col, {})
		end
	end

	vim.api.nvim_win_set_cursor(0, primary_pos)
end

function M.drop_current()
	local buf = vim.api.nvim_get_current_buf()
	local marks = get_marks(buf)
	if #marks == 0 then
		return
	end

	local p = vim.api.nvim_win_get_cursor(0)
	local pr, pc = p[1] - 1, p[2]

	local best, best_row_dist, best_col_dist
	for _, m in ipairs(marks) do
		local row_dist = math.abs(m[2] - pr)
		local col_dist = math.abs(m[3] - pc)
		if not best or row_dist < best_row_dist or (row_dist == best_row_dist and col_dist < best_col_dist) then
			best, best_row_dist, best_col_dist = m, row_dist, col_dist
		end
	end

	vim.api.nvim_buf_del_extmark(buf, ns, best[1])
	vim.api.nvim_win_set_cursor(0, { best[2] + 1, best[3] })
end

return M
