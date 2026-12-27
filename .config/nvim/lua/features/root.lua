local M = {}

M.MARKERS = {
	".git",
	"mise.toml",
	".mise.toml",
	"artisan",
	"composer.json",
	"package.json",
	"Cargo.toml",
	"wp-config.php",
}

local cache = {}

--- Return the cached project root for `bufnr` (defaults to current buffer), or `nil`.
function M.get(bufnr)
	if not bufnr or bufnr == 0 then
		bufnr = vim.api.nvim_get_current_buf()
	end

	local cached = cache[bufnr]
	if cached ~= nil then
		return cached or nil
	end

	local root = vim.fs.root(bufnr, M.MARKERS)
	cache[bufnr] = root or false
	return root
end

local group = vim.api.nvim_create_augroup("SK_RootCache", { clear = true })
vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout", "BufFilePost" }, {
	group = group,
	callback = function(args)
		cache[args.buf] = nil
	end,
})

return M
