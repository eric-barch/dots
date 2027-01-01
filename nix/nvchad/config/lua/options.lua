-- Load NvChad's default options (line numbers, indentation, clipboard, etc.).
-- Overrides and additions go after this line.
require "nvchad.options"

-- Add the tools installed by Nix (see default.nix) to Neovim's PATH. This
-- config uses Nix instead of Mason.
vim.env.PATH = vim.fn.stdpath "data" .. "/tools/bin:" .. vim.env.PATH
