return {
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    opts = {
      contrast = "hard",
      italic = { strings = false, comments = true, operators = false, folds = true },
      overrides = {
        SignColumn = { bg = "NONE" },
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "gruvbox" },
  },
}
