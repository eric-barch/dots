# NvChad configuration.

{ config, pkgs, ... }:
{
  # Links ~/.config/nvchad to the config in this repo, outside the Nix store,
  # so edits take effect without a switch and lazy.nvim can write
  # lazy-lock.json. Run it with NVIM_APPNAME=nvchad.
  xdg.configFile."nvchad".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.dots/nix/nvchad/config";

  # Tools that only Neovim needs, so that they don't have to be added to the zsh 
  # PATH. `options.lua` adds this folder to Neovim's own PATH.
  xdg.dataFile."nvchad/tools".source = pkgs.buildEnv {
    name = "nvchad-tools";
    paths = [
      # The bridge CodeCompanion uses to run Claude Code as its `claude_code`
      # adapter. Allows higher usage than bare Anthropic API.
      pkgs.claude-agent-acp
      # Lua language server.
      pkgs.lua-language-server
      # Lua formatter.
      pkgs.stylua
    ];
  };
}
