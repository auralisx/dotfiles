local M = {}

local running = false

local function geometry()
	local width = math.max(1, math.floor(vim.o.columns * 0.9))
	local height = math.max(1, math.floor(vim.o.lines * 0.9))
	return {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2) - 1,
		col = math.floor((vim.o.columns - width) / 2),
	}
end

--- Open yazi in a floating window, starting at `path` (a file or directory).
--- Files picked in yazi open in the window it was launched from.
function M.open(path)
	if running then
		return
	end
	if vim.fn.executable("yazi") == 0 then
		vim.notify("yazi is not installed", vim.log.levels.ERROR)
		return
	end

	local origin = vim.api.nvim_get_current_win()
	local chosen = vim.fn.tempname() -- yazi writes the picked files here

	local buf = vim.api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	local win = vim.api.nvim_open_win(buf, true, vim.tbl_extend("force", geometry(), { style = "minimal" }))

	-- Send <Esc> straight to yazi instead of waiting for the <Esc><Esc> mapping
	vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = buf, nowait = true })

	local resize = vim.api.nvim_create_autocmd("VimResized", {
		callback = function()
			if vim.api.nvim_win_is_valid(win) then
				vim.api.nvim_win_set_config(win, geometry())
			end
		end,
	})

	running = true
	vim.fn.jobstart({ "yazi", "--chooser-file", chosen, path or vim.fn.getcwd() }, {
		term = true,
		on_exit = vim.schedule_wrap(function()
			running = false
			vim.api.nvim_del_autocmd(resize)
			if vim.api.nvim_win_is_valid(win) then
				vim.api.nvim_win_close(win, true)
			end
			if vim.api.nvim_win_is_valid(origin) then
				vim.api.nvim_set_current_win(origin)
			end

			local files = vim.fn.filereadable(chosen) == 1 and vim.fn.readfile(chosen) or {}
			vim.fn.delete(chosen)
			for i, file in ipairs(files) do
				-- Show the first file, add the rest to the buffer list
				vim.cmd[i == 1 and "edit" or "badd"](vim.fn.fnameescape(file))
			end
			vim.cmd.checktime() -- pick up files changed inside yazi
		end),
	})
	vim.cmd.startinsert()
end

return M
