# Homebrew setup and packages shared by every Mac.
{
  inputs,
  lib,
  user,
  ...
}:
{
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    enable = true;
    inherit user;
    autoMigrate = true;

    trust.taps = [
      "teamookla/speedtest"
      "asmvik/formulae"
      "felixkratz/formulae"
    ];
  };

  homebrew = {
    enable = true;

    brews = [
      "termshark"
      "tdf"
      "lsusb"
      "teamookla/speedtest/speedtest"
      "dust"
      "nmap"
      "google-benchmark"
      "chafa"
      "delta"
      "xcodegen"
      "tldr"
      "thefuck"
      "bat"
      "lazydocker"
      "statix"
      "rust-analyzer"
      "libpq"
      "ffmpeg"
      "uv"
      "nvm"
      "automake"
      "boost"
      "catch2"
      "cmake"
      "cppcheck"
      "dos2unix"
      "fd"
      "fmt"
      "fswatch"
      "gh"
      "git"
      "go"
      "imagemagick"
      "inetutils"
      "just"
      "lsd"
      "lua-language-server"
      "luarocks"
      "make"
      "mas"
      "ninja"
      "php"
      "pnpm"
      "protobuf"
      "pyenv" # stays in brew: ~/.pyenv/shims hardcode its path
      "r"
      "gcc"
      "ripgrep"
      "rp"
      "wireshark"
      "unixodbc"
      "openssl"
      "wget"
      "zstd"
      "zlib"
      "pkg-config"
      "lazygit"
      "ruby"
      "pipx"
      "llvm@20"
      "btop"
      "asmvik/formulae/yabai"
      "asmvik/formulae/skhd"
      "felixkratz/formulae/sketchybar"
      "gpg"
    ];

    casks = [
      "wireshark-chmodbpf"
      "codex"
      "vorssaint"
      "claude-code@latest"
      "chatgpt-classic"
      "inkscape"
      "karabiner-elements"
      "slack"
      "ghostty"
      "dbeaver-community"
      "font-fira-code"
      "font-hack-nerd-font"
      "font-jetbrains-mono-nerd-font"
      "mactex"
      "pgadmin4"
      "stats"
      "tailscale-app"
      "soundsource"
      "sioyek"
      "monitorcontrol"
    ];

    masApps = {
      # "Amphetamine"       = 937984704;
      # "Dynamic Wallpaper" = 1453504509;
      # "GarageBand"        = 682658836;
      # "Goodnotes"         = 1444383602;
      # "iMovie"            = 408981434;
      # "Keynote"           = 409183694;
      # "Klack"             = 6446206067;
      # "Microsoft Excel"   = 462058435;
      # "Microsoft Word"    = 462054704;
      # "Numbers"           = 409203825;
      # "Pages"             = 409201541;
      # "PDFgear"           = 6469021132;
      # "Shadowrocket"      = 932747118;
      # "SiteSucker"        = 442168834;
      # "Telegram"          = 747648890;
      # "WeChat"            = 836500024;
      # "Xcode"             = 497799835;
      # "Yoink"             = 457622435;
    };

    taps = [
      "asmvik/formulae"
      "FelixKratz/formulae"
      "teamookla/speedtest"
    ];

    onActivation = {
      # Safe default; a host can opt in to "zap".
      cleanup = lib.mkDefault "none";
      autoUpdate = true;
      upgrade = true;
    };
  };
}
