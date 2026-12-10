{
  flake.modules.homeManager.music-production = {pkgs, ...}: {
    # TODO
    # grisey package
    # ysfx package
    # audio metric ab package
    # serum package
    # zenology package
    home.packages = with pkgs; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      tone3000
      zlcompressor
      zlequalizer
      zlspectrumequalizer
      zlsplitter
      # keep-sorted end
    ];
  };

  flake.modules.darwin.music-production = {
    homebrew.casks = [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      "benjaminchocolate/tap/carla-app"
      "bitwig-studio"
      "blackhole-2ch" # Move to nix?
      "ob-xf"
      "reaper"
      "surge-xt"
      "tdr-nova"
      "valhalla-supermassive"
      # keep-sorted end
    ];
  };
}
