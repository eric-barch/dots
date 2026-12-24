# NvChad configuration.

{ config, ... }:
{
  # Links ~/.config/nvchad to the config in this repo, outside the Nix store,
  # so edits take effect without a switch and lazy.nvim can write
  # lazy-lock.json. Run it with NVIM_APPNAME=nvchad.
  xdg.configFile."nvchad".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.dots/nix/nvchad/config";
}
