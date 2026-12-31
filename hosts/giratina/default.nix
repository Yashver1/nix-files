# Personal only what shouldn't be shared with other Macs.
{ pkgs, user, ... }:
{
  environment.systemPackages = [ pkgs.zsteg ];

  home-manager.users.${user}.programs.git.settings.user = {
    name = "Yashver1";
    email = "yashvershori@gmail.com";
  };

  homebrew = {
    brews = [
      "ffuf"
      "ghidra"
      "gobuster"
      "mysql"
      "radare2"
    ];

    casks = [
      "geekbench"
      "mullvad-vpn"
      "tidal"
    ];

    # Uninstall anything that isn't listed in this config.
    onActivation.cleanup = "zap";
  };
}
