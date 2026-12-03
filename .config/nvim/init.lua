vim.loader.enable()

local g = vim.g

-- Indicate that a Nerd Font is available (used by plugins for icons)
g.have_nerd_font = true

-- Disable unused language providers to improve startup performance
g.loaded_node_provider = 0
g.loaded_python3_provider = 0
g.loaded_perl_provider = 0
g.loaded_ruby_provider = 0

-- Disable aggressive default Markdown syntax rules
g.markdown_recommended_style = 0

for _, plugin in ipairs({
	"netrw",
	"netrwPlugin",
	"zip",
	"zipPlugin",
	"tar",
	"tarPlugin",
	"gzip",
	"tutor",
	"tutor_mode_plugin",
}) do
	vim.g["loaded_" .. plugin] = 1
end

-- Entry point for Neovim configuration.
-- Core keymap loader. define <leader> and <localleader> keys
g.mapleader = vim.keycode("<space>")
g.maplocalleader = vim.keycode("\\")

-- Auto-require everything in lua/config/ (options first, then alphabetically)
local config_dir = vim.fn.stdpath("config") .. "/lua/config"
local modules = {}

for name, kind in vim.fs.dir(config_dir, { depth = math.huge, follow = true }) do
	if kind == "file" and name:sub(-4) == ".lua" then
		local mod = "config." .. name:gsub("/init%.lua$", ""):gsub("%.lua$", ""):gsub("/", ".")
		table.insert(modules, mod)
	end
end

table.sort(modules, function(a, b)
	if a == "config.options" then
		return true
	end
	if b == "config.options" then
		return false
	end
	return a < b
end)

for _, mod in ipairs(modules) do
	require(mod)
end

vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")

vim.keymap.set("n", "<leader>u", ":Undotree<CR>", { desc = "Toggle Undotree" })

-- Enable the new UI
require("vim._core.ui2").enable({})

-- Initialize the statusline module
local statusline = require("features.statusline")
statusline.setup()
