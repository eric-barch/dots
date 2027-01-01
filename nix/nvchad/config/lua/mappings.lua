-- Load NvChad's default key mappings. Overrides and additions go after this 
-- line.
require "nvchad.mappings"

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
