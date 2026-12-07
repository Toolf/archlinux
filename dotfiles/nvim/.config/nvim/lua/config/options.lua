-- Loaded by LazyVim before plugins. Defaults: https://www.lazyvim.org/configuration/general
local opt = vim.opt

opt.relativenumber = true
opt.scrolloff = 8
opt.wrap = false
opt.colorcolumn = "100"

-- Use basedpyright (installed via `uv tool install`) for Python
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"
