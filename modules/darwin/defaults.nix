{
  flake.modules.darwin.defaults =
    { config, lib, ... }:
    let
      user = config.system.primaryUser;
      home = config.users.users.${user}.home;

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
        "com.apple.dock" = [
          "largesize"
          "magnification"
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
      # Reset-to-default deletes are off for now; put ${resetScript} back
      # at the top of this script to turn them on.
      system.activationScripts.postActivation.text = ''

        ${asUser} /usr/bin/defaults -currentHost write com.apple.screensaver idleTime -int 0 # screen saver never starts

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
          autohide-time-modifier = 0.5; # animation length multiplier; 1.0 is normal speed
          mineffect = "genie";
          orientation = "bottom";
          show-recents = false;
          tilesize = 54;

          showAppExposeGestureEnabled = true;
          showMissionControlGestureEnabled = true;

          # Hot corners: 2 = Mission Control, 3 = Application Windows, 11 = Launchpad (Apps)
          wvous-bl-corner = 11;
          wvous-br-corner = 11;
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

        # universalaccess.closeViewScrollWheelToggle = true; # ⌃ + scroll to zoom; needs Full Disk Access for the terminal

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
            "com.apple.mouse.linear" = true; # pointer acceleration off for mice
            "com.apple.sound.beep.volume" = 0.6; # alert volume ~50%
            AppleIconAppearanceTintColor = "Yellow"; # folder color
            NSGlassTintAmount = 1.0; # Liquid Glass: 0 clear, 1 solid
            SLSMenuBarUseBlurredAppearance = true; # "Show menu bar background"

            NSFont = "AtkinsonHyperlegibleNext-Regular";
            NSFontSize = 15;
            NSFixedPitchFont = "AtkinsonHyperlegibleMono-Regular";
            NSFixedPitchFontSize = 15;
          };

          "com.apple.assistant.support" = {
            "Search Queries Data Sharing Status" = 2; # 2 = don't share
            "Siri Data Sharing Opt-In Status 3.0" = 2;
            "Siri Data Sharing Opt-In Status Version" = 3;
          };

          "com.apple.desktopservices" = {
            DSDontWriteNetworkStores = true;
            DSDontWriteUSBStores = true;
          };

          # "com.apple.finder"._FXEnableColumnAutoSizing = true;

          "com.apple.Spotlight".PasteboardHistoryEnabled = true; # clipboard history

          "com.apple.universalaccess".showWindowTitlebarIcons = true;

          "com.apple.TextEdit".RichText = false;

          "com.apple.Safari" = {
            IncludeDevelopMenu = true;
            WebKitDeveloperExtrasEnabledPreferenceKey = true;
            "com.apple.Safari.ContentPageGroupIdentifier.WebKit2DeveloperExtrasEnabled" = true;
            WebKitExperimentalPreferPageRenderingUpdatesNear60FPSEnabled = false;
          };
        };
      };

      # Picking a folder in the ⌘⇧5 menu saves it as the new default; this puts it back after each saved screenshot.
      # Add -count to mdfind if the existing screenshots get into the thousands: it prints one count at startup instead of one line per file.
      launchd.user.agents.screenshot-target-reset.serviceConfig = {
        KeepAlive = true;
        ProgramArguments = [
          "/bin/sh"
          "-c"
          ''
            /usr/bin/mdfind -live 'kMDItemIsScreenCapture == 1' | while read -r _; do
              if [ "$(/usr/bin/defaults read com.apple.screencapture target 2>/dev/null)" != clipboard ]; then
                /usr/bin/defaults write com.apple.screencapture target clipboard
              fi
            done
          ''
        ];
      };
    };
}
