return {
	on_init = function(client)
		if client.workspace_folders and client.workspace_folders[1] then
			local path = client.workspace_folders[1].name
			-- Wrap both sides in vim.uv.fs_realpath if your config dir is symlinked
			if
				path ~= vim.fn.stdpath("config")
				and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
			then
				return
			end
		end

		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
			runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
			workspace = {
				checkThirdParty = false,
				library = { vim.env.VIMRUNTIME },
			},
		})

		client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })
	end,
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
			telemetry = { enable = false },
		},
	},
}
