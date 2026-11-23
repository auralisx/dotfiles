local M = {}

function M.set(specs)
	for _, spec in ipairs(specs) do
		local lhs, rhs, mode = spec[1], spec[2], spec.mode or "n"

		local opts = {}
		for k, v in pairs(spec) do
			if type(k) == "string" and k ~= "mode" and k ~= "ft" then
				opts[k] = v
			end
		end
		opts.silent = opts.silent ~= false

		if rhs and spec.ft then
			vim.api.nvim_create_autocmd("FileType", {
				pattern = spec.ft,
				callback = function(args)
					vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", opts, { buffer = args.buf }))
				end,
			})
		elseif rhs then
			vim.keymap.set(mode, lhs, rhs, opts)
		end
	end
end

return M
