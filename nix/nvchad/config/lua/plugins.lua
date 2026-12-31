-- NOTE: NvChad is being peeled away over time. The goal is to use it as a
-- starting point, remove the unneeded parts, and arrive at a custom config
-- with no dependence on NvChad or its plugins.

return {
  -- NvChad. Comes first so the specs below override its settings for the
  -- same plugins, like `base46` and `mason.nvim`. `import` loads the plugins NvChad
  -- requires for itself.
  -- TODO: Remove once the useful parts of NvChad are copied into this config.
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  -- NvChad bundles a theme plugin called `base46`. This custom fork overrides
  -- the stock installation. It adds a `terminal` theme that derives its colors 
  -- from the terminal's own palette, so Neovim matches the scheme of the shell
  -- that called it. Must be listed after NvChad in this file, because it 
  -- overrides NvChad's `base46`. Must load before the rest of the plugins 
  -- (hence `priority = 1000`, far above the default 50) because it sets 
  -- `vim.g.base46_cache`, which some of them read.
  -- TODO: Remove once the useful parts of `base46` are copied into this config.
  {
    "nvchad/base46",
    url = "https://github.com/eric-barch/base46",
    lazy = false,
    priority = 1000,
  },

  -- NvChad bundles `mason.nvim`, which installs external packages (e.g. language 
  -- servers, formatters, and distinct from Neovim plugins). Disabled here 
  -- because Nix does that instead (see `../../default.nix`). Must be listed 
  -- after NvChad in this file, because it overrides NvChad's `mason.nvim`.
  -- TODO: Remove along with NvChad, since this is only necessary because NvChad
  -- installs `mason.nvim`.
  {
    "mason-org/mason.nvim",
    enabled = false,
  },

  -- Formats files with external formatters (e.g. `stylua`). Must be listed
  -- after NvChad in this file, because its config merges over NvChad's 
  -- `conform.nvim` config. `event = 'BufWritePre'` waits to load 
  -- `conform.nvim` until the first time a buffer is about to be written to disk 
  -- (`:w`).
  {
    "stevearc/conform.nvim",
    event = 'BufWritePre',
    opts = require "configs.conform",
  },

  -- Default settings for each language server (e.g. the command to run, how to
  -- find the project root). `./configs/lspconfig.lua` customizes and/or enables
  -- servers. Uses `config` because `nvim-lspconfig` only provides config 
  -- files, with no `setup` function to pass `opts` to. This `config` replaces 
  -- NvChad's (instead of merging like `opts`), so `./configs/lspconfig.lua` 
  -- does what NvChad's `defaults()` does itself.
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Tells `lua_ls` where Neovim finds modules, so `K` and `gd` work on
  -- `require`s. Plain Lua looks for `require "options"` at `./options.lua`
  -- (relative to `:pwd`). Neovim looks for `lua/options.lua` in each
  -- runtimepath folder. `lua_ls` follows plain Lua unless `lazydev.nvim`
  -- tells it otherwise.
  {
    "folke/lazydev.nvim",
    ft = "lua",
    -- Make NvChad's type hints available to `lazydev.nvim`.
    opts = { library = { "ui/nvchad_types" } },
  },

  -- AI chat and inline edits. Loads the first time one of the `cmd` commands 
  -- runs.
  {
    "olimorris/codecompanion.nvim",
    cmd = {
      "CodeCompanion",
      "CodeCompanionChat",
      "CodeCompanionActions",
      "CodeCompanionCmd",
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter"
    },
    opts = require "configs.codecompanion",
  },
}
