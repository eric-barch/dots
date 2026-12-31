-- NvChad's options add Mason's folder to PATH. Replace it with the tools
-- installed by Nix (see default.nix).
local path = vim.env.PATH
require "nvchad.options"
vim.env.PATH = vim.fn.stdpath "data" .. "/tools/bin:" .. path

-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
