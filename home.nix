{ username, ... }:
{
  imports = [ ./nix/rex ./nix/zen ./nix/nvchad ];

  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "26.05";
}
