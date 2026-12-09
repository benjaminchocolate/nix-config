{inputs, ...}: {
  flake.modules.darwin.homebrew = {config, ...}: let
    home = config.users.users.${config.system.primaryUser}.home;
  in {
    nix-homebrew.taps = {
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      "benjaminchocolate/homebrew-tap" = inputs.homebrew-tap;
      "hammerspoon/homebrew-tap" = inputs.homebrew-hammerspoon;
      "mattt/homebrew-tap" = inputs.homebrew-mattt;
      "y3owk1n/homebrew-tap" = inputs.homebrew-y3owk1n;
      # keep-sorted end
    };

    nix-homebrew.mutableTaps = false;

    homebrew = {
      enable = true;
      greedyCasks = true;
      onActivation = {
        autoUpdate = false; # `just upgrade` updates Homebrew
        upgrade = false;
        cleanup = "zap";
        extraEnv.XDG_CONFIG_HOME = "${home}/.config"; # brew reads its trust list from here
      };

      brews = [
        # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
        # "cmake"
        # "llvm"
        # "mole"
        # "opencode"
        # "pi-coding-agent"
        # "zig@0.17"
        # "zls"
        # "zsh"
        # keep-sorted end

        # From Nix instead
        # "cloudflare-wrangler"
        # "pandoc"
      ];

      casks = [
        # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
        # "affinity"
        # "anki"
        # "antconc"
        # "audacity"
        # "beeper"
        "benjaminchocolate/tap/carla-app"
        # "benjaminchocolate/tap/matlab-package-manager"
        # "benjaminchocolate/tap/matlab@2026b"
        "benjaminchocolate/tap/mpv-app"
        "bitwig-studio"
        "blackhole-2ch"
        # "blender"
        "claude"
        # "claude-code"
        # "freecad"
        # "ghostty"
        # "github"
        "hammerspoon/tap/hammerspoon2"
        "karabiner-elements"
        # "kdenlive"
        # "kicad"
        # "ltspice"
        "lulu"
        "mattt/tap/imcp"
        # "mixxx"
        # "moonlight"
        "mos"
        "motu-m-series"
        "netnewswire"
        "ob-xf"
        "obs"
        "reaper"
        # "solidcraft"
        "surge-xt"
        # "syntax-highlight"
        "tdr-nova"
        "tone3000"
        # "touchdesigner"
        "ungoogled-chromium"
        # "valhalla-supermassive"
        # "wireshark-app"
        # "y3owk1n/tap/neru"
        "youlean-loudness-meter"
        # keep-sorted end
      ];

      # Not pinned: the App Store always installs the latest version
      masApps = {
        # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
        Copilot = 1447330651;
        CSE = 6445840140;
        Looq = 6760281430;
        "Microsoft Excel" = 462058435;
        "Microsoft Word" = 462054704;
        # ScreenZen = 1541027222;
        # "SingleFile for Safari" = 6444322545;
        # Stremio = 6741710156;
        wBlock = 6746388723;
        # Xcode = 497799835;
        # keep-sorted end
      };
    };
  };
}
