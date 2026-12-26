# NvChad configuration.

{ config, pkgs, ... }:
{
  # Links ~/.config/nvchad to the config in this repo, outside the Nix store,
  # so edits take effect without a switch and lazy.nvim can write
  # lazy-lock.json. Run it with NVIM_APPNAME=nvchad.
  xdg.configFile."nvchad".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.dots/nix/nvchad/config";

  # The bridge CodeCompanion uses to run Claude Code as its `claude_code`
  # adapter. It must be on PATH.
  home.packages = [ pkgs.claude-agent-acp ];
}
