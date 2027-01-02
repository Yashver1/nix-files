# System settings shared by every Mac.
{
  pkgs,
  inputs,
  user,
  ...
}:
{
  imports = [
    ./homebrew.nix
    ./macos.nix
    inputs.home-manager.darwinModules.home-manager
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # Nix itself is not managed by nix-darwin.
  nix.enable = false;

  environment.systemPackages = with pkgs; [
    tree-sitter
    ngrok
    ttyper
    fastfetch
    rustc
    cargo
    rustfmt
    nixfmt
    nix-search-tv
    patchelf
  ];

  system.primaryUser = user;

  users.users.${user} = {
    name = user;
    home = "/Users/${user}";
    shell = pkgs.zsh;
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs user; };
    users.${user} = import ./home.nix;
    backupFileExtension = "backup";
  };

  # Set Git commit hash for darwin-version.
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;
}
