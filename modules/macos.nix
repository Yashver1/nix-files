# macOS preferences shared by every Mac.
# Only settings that differ from the macOS defaults, or that yabai relies on.
{
  # Touch ID for sudo; `reattach` makes it work inside tmux.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  system.defaults = {
    dock = {
      autohide = true;
      expose-group-apps = true;
      largesize = 83;
      magnification = true;
      mru-spaces = false; # keep space order fixed for yabai
      tilesize = 58;
    };

    finder = {
      AppleShowAllFiles = true;
      FXDefaultSearchScope = "SCcf"; # current folder
      FXPreferredViewStyle = "Nlsv"; # list view
      NewWindowTarget = "Home";
      ShowExternalHardDrivesOnDesktop = false;
      ShowHardDrivesOnDesktop = false;
      ShowMountedServersOnDesktop = false;
      ShowPathbar = true;
      ShowRemovableMediaOnDesktop = false;
      ShowStatusBar = true;
    };

    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      AppleMeasurementUnits = "Centimeters";
      AppleMetricUnits = 1;
      AppleShowAllExtensions = true;
      AppleTemperatureUnit = "Celsius";
      NSAutomaticWindowAnimationsEnabled = false;
      NSWindowResizeTime = 0.001;
      NSWindowShouldDragOnGesture = true;
      _HIHideMenuBar = true; # sketchybar replaces it
    };

    WindowManager = {
      EnableStandardClickToShowDesktop = false;
      EnableTiledWindowMargins = false;
      EnableTilingByEdgeDrag = false;
      EnableTilingOptionAccelerator = false;
      EnableTopTilingByEdgeDrag = false;
      StandardHideDesktopIcons = true;
    };

    screencapture.target = "clipboard";
    spaces.spans-displays = false; # separate spaces per display, for yabai
  };
}
