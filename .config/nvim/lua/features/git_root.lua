local M = {}

--- Find the git repo for the current buffer: search from its folder up to the
--- folder nvim was opened in, then fall back to the repo nvim was opened in.
function M.get()
	-- Real paths, so files behind symlinks lead to the repo they live in
	local cwd = vim.uv.fs_realpath(vim.fn.getcwd())
	if not cwd then
		return nil
	end

	local name = vim.api.nvim_buf_get_name(0)
	-- New files don't exist yet, so use their folder instead
	local path = name ~= "" and (vim.uv.fs_realpath(name) or vim.uv.fs_realpath(vim.fs.dirname(name)))

	if path and vim.fs.relpath(cwd, path) then
		local git = vim.fs.find(".git", { path = path, upward = true, stop = vim.fs.dirname(cwd) })[1]
		if git then
			return vim.fs.dirname(git)
		end
	end

	return vim.fs.root(cwd, ".git")
end

--- Call `open` with the repo as its `cwd`, or show a message if there is none.
function M.with(open)
	local root = M.get()
	if root then
		open({ cwd = root })
	else
		vim.notify("No git repository found", vim.log.levels.WARN)
	end
end

return M
