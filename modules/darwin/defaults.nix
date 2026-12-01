{
  flake.modules.darwin.defaults =
    { config, lib, ... }:
    let
      user = config.system.primaryUser;
      home = config.users.users.${user}.home;
      dockIconSize = 64;

      # Keys deleted on every switch so macOS uses its built-in default
      resetToDefault = {
        NSGlobalDomain = [
          "AppleAccentColor"
          "AppleHighlightColor"
          "AppleIconAppearanceTheme"
          "AppleMenuBarVisibleInFullscreen"
          "AppleShowScrollBars"
          "_HIHideMenuBar"
          "com.apple.mouse.doubleClickThreshold"
          "com.apple.mouse.scaling"
          "com.apple.scrollwheel.scaling"
          "com.apple.trackpad.scaling"
        ];
      };

      asUser = "launchctl asuser \"$(id -u -- ${user})\" sudo --user=${user} --";

      resetScript = lib.concatStringsSep "\n" (
        lib.flatten (
          lib.mapAttrsToList (
            domain: keys:
            map (
              key:
              "${asUser} /usr/bin/defaults delete ${lib.escapeShellArg domain} ${lib.escapeShellArg key} 2>/dev/null || true"
            ) keys
          ) resetToDefault
        )
      );
    in
    {
      system.activationScripts.postActivation.text = ''
        ${resetScript}

        ${asUser} /usr/bin/defaults -currentHost write com.apple.screensaver idleTime -int 0 # screen saver never starts
        ${asUser} /bin/mkdir -p ${lib.escapeShellArg config.system.defaults.screencapture.location}

        crash="/Library/Application Support/CrashReporter/DiagnosticMessagesHistory.plist"
        /usr/bin/defaults write "$crash" AutoSubmit -bool true
        /usr/bin/defaults write "$crash" ThirdPartyDataSubmit -bool false
      '';

      system.defaults = {
        ".GlobalPreferences"."com.apple.sound.beep.sound" = "/System/Library/Sounds/Basso.aiff"; # "Mezzo" in Settings

        NSGlobalDomain = {
          AppleInterfaceStyleSwitchesAutomatically = true;
          ApplePressAndHoldEnabled = false; # held letters repeat instead of showing the accent picker
          AppleWindowTabbingMode = "always";
          InitialKeyRepeat = 15; # in 15 ms units
          KeyRepeat = 2; # fastest the slider allows
          NSAutomaticDashSubstitutionEnabled = false;
          NSAutomaticQuoteSubstitutionEnabled = false;
          NSNavPanelExpandedStateForSaveMode = true;
          NSNavPanelExpandedStateForSaveMode2 = true;
          "com.apple.springing.delay" = 0.2;
          "com.apple.springing.enabled" = true;
        };

        dock = {
          autohide = true;
          autohide-delay = 0.1; # seconds before it starts showing
          autohide-time-modifier = 0.7; # animation length multiplier; 1.0 is normal speed
          largesize = dockIconSize + 4;
          magnification = true;
          mineffect = "genie";
          orientation = "bottom";
          show-recents = false;
          tilesize = dockIconSize;

          showAppExposeGestureEnabled = true;
          showMissionControlGestureEnabled = true;

          # Hot corners: 2 = Mission Control, 3 = Application Windows
          wvous-bl-corner = 3;
          wvous-br-corner = 3;
          wvous-tl-corner = 2;
          wvous-tr-corner = 2;
        };

        finder = {
          AppleShowAllExtensions = true;
          AppleShowAllFiles = true;
          FXDefaultSearchScope = "SCcf"; # search the current folder
          FXEnableExtensionChangeWarning = false;
          FXPreferredViewStyle = "Nlsv"; # list view
          FXRemoveOldTrashItems = true; # after 30 days
          NewWindowTarget = "Home";
          ShowPathbar = true;
          ShowStatusBar = true;
          _FXShowPosixPathInTitle = true;
          _FXSortFoldersFirst = true;

          CreateDesktop = true; # false also removes desktop right-click and drag-select
          ShowExternalHardDrivesOnDesktop = false;
          ShowHardDrivesOnDesktop = false;
          ShowMountedServersOnDesktop = false;
          ShowRemovableMediaOnDesktop = false;
        };

        screencapture = {
          disable-shadow = true;
          include-date = true;
          location = "${home}/Desktop/Screenshots";
          show-thumbnail = true;
          target = "clipboard";
          type = "png";
        };

        loginwindow.HideUserAvatarAndName = true;

        menuExtraClock = {
          ShowAMPM = true;
          ShowDate = 1;
          ShowDayOfWeek = true;
        };

        universalaccess.closeViewScrollWheelToggle = true; # ⌃ + scroll to zoom; needs Full Disk Access for the terminal

        WindowManager = {
          GloballyEnabled = false; # Stage Manager
          EnableStandardClickToShowDesktop = true;
          EnableTiledWindowMargins = false;
          HideDesktop = true;
          StageManagerHideWidgets = true;
          StandardHideDesktopIcons = true;
          StandardHideWidgets = true;
        };

        # No nix-darwin option for these (`defaults write <domain> <key>`)
        CustomUserPreferences = {
          NSGlobalDomain = {
            AppleActionOnDoubleClick = "Fill"; # double-clicking a title bar
            AppleIconAppearanceTintColor = "Yellow"; # folder color
            NSGlassTintAmount = 1.0; # Liquid Glass: 0 clear, 1 solid
            SLSMenuBarUseBlurredAppearance = true; # "Show menu bar background"

            NSFont = "AtkinsonHyperlegibleNext-Regular";
            NSFontSize = 15;
            NSFixedPitchFont = "AtkinsonHyperlegibleMono-Regular";
            NSFixedPitchFontSize = 15;
          };

          "com.apple.assistant.support"."Siri Data Sharing Opt-In Status" = 2; # 2 = don't share

          "com.apple.desktopservices" = {
            DSDontWriteNetworkStores = true;
            DSDontWriteUSBStores = true;
          };

          "com.apple.finder"._FXEnableColumnAutoSizing = true;

          "com.apple.TextEdit".RichText = false;

          "com.apple.Safari" = {
            IncludeDevelopMenu = true;
            WebKitDeveloperExtrasEnabledPreferenceKey = true;
            "com.apple.Safari.ContentPageGroupIdentifier.WebKit2DeveloperExtrasEnabled" = true;
            WebKitExperimentalPreferPageRenderingUpdatesNear60FPSEnabled = false;
          };

          "org.hammerspoon.Hammerspoon".MJConfigFile = "~/.config/hammerspoon/init.lua";
        };
      };
    };
}
