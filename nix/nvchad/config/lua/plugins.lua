return {
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  -- loads first because it sets `vim.g.base46_cache`, which other plugins read
  {
    "nvchad/base46",
    url = "https://github.com/eric-barch/base46",
    lazy = false,
    priority = 1000,
  },

  -- Nix installs language servers and formatters instead (see default.nix)
  {
    "mason-org/mason.nvim",
    enabled = false,
  },

  {
    "stevearc/conform.nvim",
    event = 'BufWritePre',
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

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
    opts = function()
      return require "configs.codecompanion"
    end,
  },
}
