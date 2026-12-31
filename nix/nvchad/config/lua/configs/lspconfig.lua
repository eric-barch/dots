-- Resolves `require("lazy")` to lazy.nvim instead of `lua/configs/lazy.lua`,
-- which lua_ls otherwise matches because its path ends in `lazy.lua`
vim.lsp.config("lua_ls", { settings = { Lua = { runtime = { pathStrict = true } } } })

require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls" }
vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers 
