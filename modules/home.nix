# User environment shared by every Mac.
{
  inputs,
  config,
  lib,
  pkgs,
  user,
  ...
}:
let
  flake = "${config.home.homeDirectory}/.config/nix";
  dotfiles = "${flake}/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  xdg.configFile = {
    "ghostty/config".source = link "ghostty/config";
    "nvim".source = link "nvim";
    "yabai".source = link "yabai";
    "skhd".source = link "skhd";
    "sketchybar".source = link "sketchybar";
  };

  home.username = user;
  home.homeDirectory = "/Users/${user}";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.

  home.packages = [
    #inputs.nixpkgs-nvim.legacyPackages.${pkgs.stdenv.hostPlatform.system}.neovim
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.broot = {
    enable = true;
    settings = {
      modal = true;
    };
  };

  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history.size = 1000000;
    history.ignoreAllDups = true;
    history.path = "$HOME/.zsh_history";
    history.ignorePatterns = [
      "rm *"
      "pkill *"
      "cp *"
    ];

    shellAliases = {
      la = "broot -sdph";
      ls = "lsd";
      # Build first, so a config that doesn't build never gets committed or pushed.
      # The build can update flake.lock, so stage it again before committing.
      gnb = "git -C ${flake} add . && nix build --no-link \"${flake}#darwinConfigurations.$(scutil --get LocalHostName).system\" && git -C ${flake} add flake.lock && git -C ${flake} commit -m \"flake update: nix-darwin ($(scutil --get LocalHostName))\" && git -C ${flake} push origin HEAD && sudo darwin-rebuild switch --flake ${flake}";
      ns = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history";
      nb = "sudo darwin-rebuild switch --flake ${flake}";
    };

    localVariables = {
      ZSH_DISABLE_COMPFIX = "true";
    };

    # zprof.enable = true;

    initContent = lib.mkMerge [
      (lib.mkOrder 550 ''
        zstyle ':omz:plugins:nvm' lazy yes
        function zvm_config() {
          ZVM_NORMAL_MODE_CURSOR=$ZVM_CURSOR_BLOCK
          ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BEAM
          ZVM_SYSTEM_CLIPBOARD_ENABLED=true
          ZVM_VI_HIGHLIGHT_BACKGROUND=black
        }
      '')
      ''
        # Pyenv
        export PYENV_ROOT="$HOME/.pyenv"
        [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
        eval "$(pyenv init -)"

        # f*ck
        eval $(thefuck --alias)

        # nvm stays lazy, but programs like nvim need a real node on PATH.
        # Uses the newest installed version; `nvm use` still overrides it.
        node_dirs=($HOME/.nvm/versions/node/*(N/nOn))
        (( $#node_dirs )) && path=($node_dirs[1]/bin $path)
        unset node_dirs

        # NVM (Homebrew) [WILL use omz plugin instead]
        # export HOMEBREW_PREFIX="/opt/homebrew"
        # export NVM_DIR="$HOME/.nvm"
        # [ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ] && \. "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
        # [ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ] && \. "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"
      ''
    ];

    envExtra = ''
      KEYTIMEOUT=1
      # VI_MODE_SET_CURSOR=true
      # VI_MODE_CURSOR_NORMAL=2
      # VI_MODE_CURSOR_VISUAL=2
      # VI_MODE_CURSOR_INSERT=6
      # VI_MODE_CURSOR_OPPEND=6
      # MODE_INDICATOR=" "
      # INSERT_MODE_INDICATOR=" "
    '';

    plugins = [
      {
        name = "zsh-nix-shell";
        file = "nix-shell.plugin.zsh";
        src = pkgs.fetchFromGitHub {
          owner = "chisui";
          repo = "zsh-nix-shell";
          rev = "v0.8.0";
          sha256 = "1lzrn0n4fxfcgg65v0qhnj7wnybybqzs4adz7xsrkgmcsr0ii8b7";
        };
      }
      {
        name = "vi-mode";
        src = pkgs.zsh-vi-mode;
        file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      }
    ];

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "nvm"
        "macos"
        "zsh-interactive-cd"
      ];
    };
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.avm/bin"
    "/opt/homebrew/bin"
    "$HOME/go/bin"
    "/Applications/010 Editor.app/Contents/CmdLine"
    "$HOME/.cargo/bin"
    "/Library/TeX/texbin"
  ];

  # Name and email are set per host.
  programs.git = {
    enable = true;
    package = null; # use Homebrew's git, which is set up for the macOS keychain
    signing.format = null;
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.starship.enable = true;

  programs.fzf.enable = true;

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    FZF_COMPLETION_TRIGGER = "~~";
  };

  programs.tmux = {
    enable = true;

    prefix = "C-\\\\";
    # Loaded from `plugins` below instead, so its settings win over the defaults.
    sensibleOnTop = false;
    shell = "${pkgs.zsh}/bin/zsh";
    plugins = with pkgs.tmuxPlugins; [
      sensible

      {
        plugin = vim-tmux-navigator;
        extraConfig = ''
          set -g @vim_navigator_mapping_left 'C-h'
          set -g @vim_navigator_mapping_right 'C-l'
          set -g @vim_navigator_mapping_up 'C-k'
          set -g @vim_navigator_mapping_down 'C-j'
          set -g @vim_navigator_prefix_mapping_clear_screen ""
        '';
      }

      {
        plugin = minimal-tmux-status;
        extraConfig = ''
          set -g @minimal-tmux-left false
          set -g @minimal-tmux-fg "#000000"
          set -g @minimal-tmux-bg "#d1cecb"
          set -g @minimal-tmux-status "bottom"
        '';
      }

      {
        plugin = copycat;
      }

      {
        plugin = yank;
      }

    ];

    extraConfig = ''
      set -g mouse on
      set -g allow-passthrough on
      set -g window-status-current-style default
      bind -n M-k resize-pane -U 5
      bind -n M-j resize-pane -D 5
      bind -n M-h resize-pane -L 5
      bind -n M-l resize-pane -R 5
      bind-key Escape copy-mode
      bind -r C-h previous-window
      bind -r C-l next-window
      bind-key L last-window
      bind-key b last-window
      bind r source-file ~/.config/tmux/tmux.conf \; display "tmux reloaded"
      setw -g mode-keys vi

      bind-key | split-window -h -c "#{pane_current_path}"
      bind-key _ split-window -v -c "#{pane_current_path}"
    '';

  };

  programs.man.generateCaches = true;
}
