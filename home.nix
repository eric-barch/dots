{ ... }:
{
  imports = [ ./nix/rex ./nix/zen ];

  home.username = "ericbarch";
  home.homeDirectory = "/Users/ericbarch";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
