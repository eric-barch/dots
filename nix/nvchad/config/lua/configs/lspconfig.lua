local nvchad_lspconfig = require "nvchad.configs.lspconfig"

-- NvChad's `defaults()`, minus its `lua_ls` settings. Its hand-written library
-- list overlaps the one `lazydev.nvim` builds, and `lua_ls` loses its built-in
-- definitions (`require`, `vim`) when lazydev adds to it mid-session.
dofile(vim.g.base46_cache .. "lsp")
require("nvchad.lsp").diagnostic_config()
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    nvchad_lspconfig.on_attach(nil, args.buf)
  end,
})
vim.lsp.config("*", { capabilities = nvchad_lspconfig.capabilities, on_init = nvchad_lspconfig.on_init })

vim.lsp.enable { "lua_ls", "html", "cssls" }
