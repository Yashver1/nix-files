{
  description = "My Hosts";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # Pinned separately so neovim doesn't change with nixpkgs updates.
    # nixpkgs-nvim.url = "github:nixos/nixpkgs/0182a361324364ae3f436a63005877674cf45efb";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
      inputs.brew-src.follows = "brew-src";
    };

    # Top-level so flake.lock pins it; move it with `nix flake update brew-src`.
    brew-src = {
      url = "github:Homebrew/brew/main";
      flake = false;
    };
  };

  outputs =
    inputs@{ nix-darwin, ... }:
    let
      # `user` is the macOS account name on that machine.
      mkDarwin =
        { user, host }:
        nix-darwin.lib.darwinSystem {
          specialArgs = { inherit inputs user; };
          modules = [
            ./modules/darwin.nix
            host
          ];
        };
    in
    {
      # Each name must match `scutil --get LocalHostName` on that Mac.
      darwinConfigurations = {
        "Yashvers-MacBook-Pro" = mkDarwin {
          user = "yashver";
          host = ./hosts/giratina;
        };
      };
    };
}
