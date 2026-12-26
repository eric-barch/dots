{ username, ... }:
{
  imports = [ ./nix/claude ./nix/nvchad ./nix/rex ./nix/zen ];

  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "26.05";
}
