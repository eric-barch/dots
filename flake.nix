{
  description = "eric's macOS nix-darwin and home manager config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = { nixpkgs, home-manager, nix-darwin, ... }@inputs:
    let
      # Non-free packages to allow, by name. Everything else must be free.
      allowUnfreePredicate =
        pkg: builtins.elem (nixpkgs.lib.getName pkg) [ "claude-code" ];

      # The same config for each Mac. Only the account name differs.
      mkMac = username: nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs username; };
        modules = [
          ./darwin.nix
          { nixpkgs.config = { inherit allowUnfreePredicate; }; }
        ];
      };
    in
    {
      # Each is named after the Mac's account name, e.g.
      # `darwin-rebuild switch --flake ~/.dots#eric`.
      darwinConfigurations = {
        ericbarch = mkMac "ericbarch";
        eric = mkMac "eric";
      };

      # Home Manager on its own, without nix-darwin's macOS settings, for a Mac
      # not yet switched to nix-darwin.
      # TODO: Remove once every Mac has switched to nix-darwin.
      homeConfigurations.ericbarch = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "aarch64-darwin";
          config = { inherit allowUnfreePredicate; };
        };
        extraSpecialArgs = { inherit inputs; username = "ericbarch"; };
        modules = [
          ./home.nix
          { programs.home-manager.enable = true; }
        ];
      };
    };
}
