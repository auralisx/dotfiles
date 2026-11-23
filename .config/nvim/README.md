# Neovim Config

Personal Neovim config.

## Directory Structure

```text
.
├── after/
│   └── ftplugin/            # Filetype-specific settings
├── lua/
│   ├── config/
│   │   ├── options.lua      # Editor options and diagnostics
│   │   ├── autocmds.lua     # Autocommands and :PackClean
│   │   └── keymaps/         # Plugin independent keymaps
│   └── features/            # Custom features (statusline, file:line reference)
├── plugin/                  # One file per plugin or concern, auto-sourced
├── init.lua                 # Entry point
└── nvim-pack-lock.json      # vim.pack lockfile
```

