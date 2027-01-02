# Personal only what shouldn't be shared with other Macs.
{ pkgs, user, ... }:
{
  environment.systemPackages = [
    pkgs.zsteg
    pkgs.claude-agent-acp
    pkgs.codex-acp
    pkgs.antigravity-cli
  ];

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

    onActivation.cleanup = "zap";
  };
}
