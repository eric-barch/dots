# macOS system configuration, applied with `darwin-rebuild`. Runs `home.nix`
# for the user as part of the same switch.

{ inputs, pkgs, username, ... }:
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ./nix/macos
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
  # The user whose settings `system.defaults` changes.
  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  # Turns on flakes and the `nix` command for everyone, so no per-user
  # `nix.conf` is needed.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # nix-darwin runs the Nix daemon from nixpkgs. Its default Nix is older than
  # the one the Nix installer sets up, so this uses the newest release instead.
  nix.package = pkgs.nixVersions.latest;

  # Lets nix-darwin write `/etc/zshenv` and put its own commands, like
  # `darwin-rebuild`, on PATH. Completion and the prompt are left to the zsh
  # config in `zsh/`.
  programs.zsh = {
    enable = true;
    enableCompletion = false;
    promptInit = "";
  };
  # Makes zsh read its config from `~/.config/zsh` instead of `~`.
  environment.variables.ZDOTDIR = "$HOME/.config/zsh";

  # HACK: Before nix-darwin, `/etc/zshenv` was written by hand to set ZDOTDIR,
  # and nix-darwin refuses to replace a file it doesn't recognize. These are
  # the hashes of that hand-written file, with one or two trailing newlines,
  # so nix-darwin replaces it without a manual rename.
  # TODO: Remove once every Mac has switched to nix-darwin.
  environment.etc."zshenv".knownSha256Hashes = [
    "c104a8641c823cf73bb4af9a7cafc7089c369a5d0b1b5945ede7114d35e0b12a"
    "514ecc6838d7619aa1f6b58f45f50111502dacf8a8da93806f398ce387b68596"
  ];

  home-manager = {
    users.${username} = import ./home.nix;
    extraSpecialArgs = { inherit inputs username; };
    # Uses this flake's nixpkgs instead of a separate copy.
    useGlobalPkgs = true;
    # Renames files that would be overwritten, instead of failing.
    backupFileExtension = "backup";
  };
}
