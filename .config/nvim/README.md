# Neovim Config

Personal Neovim 0.13 configuration built around:

- **Defaults first** — keep built-in Neovim behavior unless overriding it clearly helps.
- **Minimal plugins** — prefer small Lua modules and built-in packages over extra plugins.
- **Terminal-native tools** — reuse external CLI tools (file manager, git, search, runtimes) instead of duplicating them in Lua.

## Layout

```text
.
├── after/lsp/          # Per-server LSP overrides
├── lua/
│   ├── config/         # Options, autocmds, and core keymaps (auto-required)
│   └── features/       # Small custom modules
├── plugin/             # Plugin configs and keymaps (auto-sourced)
├── init.lua            # Entry point and built-in package setup
└── nvim-pack-lock.json # vim.pack lockfile
```
