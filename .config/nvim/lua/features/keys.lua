local M = {}

local ft_group = vim.api.nvim_create_augroup("SK_KeymapFT", { clear = true })

M.groups = {}

function M.group(prefix, desc, mode)
	table.insert(M.groups, {
		mode = mode or { "n", "x" },
		keys = prefix,
		desc = desc,
	})
end

function M.set(specs, defaults)
	for _, spec in ipairs(specs) do
		local lhs, rhs, mode = spec[1], spec[2], spec.mode or "n"
		if rhs then
			local opts = vim.tbl_extend("force", { silent = true }, defaults or {})
			for k, v in pairs(spec) do
				if type(k) == "string" and k ~= "mode" and k ~= "ft" then
					opts[k] = v
				end
			end

			if spec.ft then
				vim.api.nvim_create_autocmd("FileType", {
					group = ft_group,
					pattern = spec.ft,
					callback = function(args)
						vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", opts, { buffer = args.buf }))
					end,
				})
			else
				vim.keymap.set(mode, lhs, rhs, opts)
			end
		end
	end
end

return M
