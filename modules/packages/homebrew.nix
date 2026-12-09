{ inputs, ... }:
{
  flake.modules.darwin.homebrew =
    { config, ... }:
    let
      home = config.users.users.${config.system.primaryUser}.home;
    in
    {
      nix-homebrew.taps = {
        "benjaminchocolate/homebrew-tap" = inputs.homebrew-tap;
        "hammerspoon/homebrew-tap" = inputs.homebrew-hammerspoon;
        "mattt/homebrew-tap" = inputs.homebrew-mattt;
        "y3owk1n/homebrew-tap" = inputs.homebrew-y3owk1n;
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

        # add claude repo cleanup

        brews = [
          # "mole"

          # Disabled
          # "cmake"
          # "llvm"
          # "opencode"
          # "pi-coding-agent"
          # "zig@0.17"
          # "zls"
          # "zsh"

          # From Nix instead
          #"cloudflare-wrangler"
          #"pandoc"
        ];

        casks = [
          #"affinity"
          #"anki"
          "antconc"
          #"audacity"
          #"beeper"
          "lulu"
          "benjaminchocolate/tap/carla-app"
          "benjaminchocolate/tap/mpv-app"
          "bitwig-studio"
          "blackhole-2ch"
          "tdr-nova"
          "youlean-loudness-meter"
          "reaper"
          #"blender"
          "claude"
          #"claude-code"
          #"ghostty"
          #"github"
          "hammerspoon/tap/hammerspoon2"
          "karabiner-elements"
          #"kdenlive"
          #"kicad"
          #"ltspice"
          "mattt/tap/imcp"
          "mos"
          "motu-m-series"
          "netnewswire"
          "obs"
          #"solidcraft"
          "surge-xt"
          "ob-xf"
          #"syntax-highlight"
          "tone3000"
          #"y3owk1n/tap/neru"

          "ungoogled-chromium"

          # Disabled
          #"benjaminchocolate/tap/matlab-package-manager"
          #"benjaminchocolate/tap/matlab@2026b"
          #"freecad"
          #"mixxx"
          #"moonlight"
          #"ob-xf"
          #"touchdesigner"
          #"valhalla-supermassive"
          #"wireshark-app"
        ];

        # Not pinned: the App Store always installs the latest version
        masApps = {
          #Copilot = 1447330651;
          #CSE = 6445840140;
          #"Microsoft Excel" = 462058435;
          #"Microsoft Word" = 462054704;
          #ScreenZen = 1541027222;
          #"SingleFile for Safari" = 6444322545;
          #Stremio = 6741710156; # This could fail
          #wBlock = 6746388723;
          #Xcode = 497799835;
          Copilot = 1447330651;
          CSE = 6445840140;
          Looq = 6760281430;
          "Microsoft Excel" = 462058435;
          "Microsoft Word" = 462054704;
          wBlock = 6746388723;
        };
      };
    };
}
