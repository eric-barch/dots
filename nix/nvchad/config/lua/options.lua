require "nvchad.options"

-- Add the tools installed by Nix (see default.nix) to Neovim's PATH
vim.env.PATH = vim.fn.stdpath "data" .. "/tools/bin:" .. vim.env.PATH

-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
