-- AI chat and inline edits. See `:help codecompanion`.
--
-- Secrets come from 1Password (Barch Family > Private) when an adapter
-- starts, never from this repo.

local adapters = require "codecompanion.adapters"

return {
  adapters = {
    -- Claude Code through `claude-agent-acp`, on the Claude subscription
    acp = {
      claude_code = function()
        return adapters.extend("claude_code", {
          env = {
            -- "Claude Code (codecompanion.nvim)"
            CLAUDE_CODE_OAUTH_TOKEN = "cmd:op read op://Private/w54vy3xqgtc65ayqz4bk4sjabq/credential",
          },
        })
      end,
    },
    -- The Anthropic API, billed per token
    http = {
      anthropic = function()
        return adapters.extend("anthropic", {
          env = {
            -- "Anthropic (codecompanion.nvim)"
            api_key = "cmd:op read op://Private/xakspen4v6krujc44d2wlotiaq/credential",
          },
        })
      end,
    },
  },

  interactions = {
    chat = { adapter = "claude_code" },
    inline = { adapter = "claude_code" },
    -- These only work with API adapters
    cmd = { adapter = "anthropic" },
    background = { adapter = "anthropic" },
  },
}
