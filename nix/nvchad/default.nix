# NvChad configuration.

{ config, pkgs, ... }:
{
  # Link `./config` to `~/.config/nvchad`, outside the Nix store, so edits take 
  # effect without a switch and lazy.nvim can write `lazy-lock.json`. Run this 
  # version of Neovim (instead of the default config at `~/.nvim`) by setting 
  # `NVIM_APPNAME=nvchad` before calling `nvim`.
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
