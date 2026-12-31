-- Set the space key as the keyboard shortcut leader. For example, <Space>
-- followed by <X> closes a buffer. If `mapleader` was instead `","`, the 
-- command would be <,> followed by <X>.
vim.g.mapleader = " "

-- Where `lazy.nvim`, the plugin manager, is installed. This only sets local
-- constant `lazy_path` to what the path _should_ be, e.g. 
-- `~/.local/share/nvchad/lazy/lazy.nvim`. It doesn't check that it actually 
-- exists.
local lazy_path = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

-- If `lazy_path` doesn't exist...
if not vim.uv.fs_stat(lazy_path) then
  -- then clone it from GitHub, installing it at `lazy_path`.
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazy_path }
end

-- Add `lazy_path` to the beginning of Neovim's `runtimepath`, the list of
-- directories Neovim searches for the files it needs while running (for 
-- example, plugins, lua modules, and help docs). Without this, 
-- `require("lazy")` below would fail.
vim.opt.rtp:prepend(lazy_path)

-- The `lazy.nvim` plugin spec for NvChad. For the shape of the spec, see
-- `:h lazy.nvim*plugin-spec`.
local nv_chad = {
  "NvChad/NvChad",
  lazy = false,
  branch = "v2.5",
  import = "nvchad.plugins"
}

-- Not a plugin spec itself; loads the user's plugins from `./lua/plugins/`.
local user_plugins = { import = "plugins" }


local lazy_plugins = {
  nv_chad,
  user_plugins
}

-- Set local constant `lazy_config` to the table returned by 
-- `./lua/configs/lazy.lua`.
local lazy_config = require "configs.lazy"

-- Neovim looks for `"lazy"` in the `lua/` directory of each directory on 
-- `runtimepath`, taking the first match. Because `lazy_path` was prepended to 
-- `runtimepath` above, in this case the match will be
-- `~/.local/share/nvchad/lazy/lazy.nvim/lua/lazy/init.lua`.
require("lazy").setup(lazy_plugins, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")
require("base46.palette").setup()

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
