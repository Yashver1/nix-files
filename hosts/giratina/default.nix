# Personal only what shouldn't be shared with other Macs.
{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.zsteg ];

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
