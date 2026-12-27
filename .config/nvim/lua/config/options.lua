local o = vim.o
local opt = vim.opt

local indent = 2

o.expandtab = true
o.tabstop = indent
o.shiftwidth = indent
o.softtabstop = indent
o.shiftround = true

o.ignorecase = true
o.smartcase = true
o.infercase = true
o.spelloptions = "camel"

o.number = true
o.relativenumber = true

o.confirm = true
o.wildmode = "longest:full,full"
opt.wildignore:append("*/node_modules/*")
o.completeopt = { "menu", "menuone", "noselect", "popup", "preview" }
o.grepprg = "rg --vimgrep"

o.foldlevel = 99
o.foldlevelstart = 99
o.foldmethod = "expr"
o.foldexpr = vim.treesitter.foldexpr
o.foldtext = ""

o.swapfile = false
o.writebackup = false
o.undofile = true

o.sessionoptions = {
	"buffers",
	"curdir",
	"tabpages",
	"winsize",
	"winpos",
	"help",
	"globals",
	"skiprtp",
	"folds",
}

if vim.fn.executable("fish") == 1 then
	o.shell = "fish"
end

o.splitbelow = true
o.splitright = true
o.splitkeep = "screen"

o.scrolloff = 8
o.sidescrolloff = 8
o.winminwidth = 5

o.cursorline = true
o.signcolumn = "yes:2"
o.pumheight = 10
o.laststatus = 3

o.wrap = false
o.linebreak = true
o.breakindent = true

o.winborder = "rounded"
o.virtualedit = "block"
o.smoothscroll = true

o.fillchars = {
	foldopen = "",
	foldclose = "",
	fold = " ",
	foldsep = " ",
	diff = "╱",
	eob = " ",
}

vim.diagnostic.config({
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = " ",
		},
	},
	virtual_text = {
		severity = vim.diagnostic.severity.ERROR,
	},
	severity_sort = true,
})
