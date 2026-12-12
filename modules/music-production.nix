{
  flake.modules.homeManager.music-production = {
    lib,
    pkgs,
    ...
  }: let
    # TODO
    # grisey package
    # ysfx package
    # audio metric ab package
    # serum package
    # zenology package
    plugins = with pkgs; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      tone3000
      zlcompressor
      zlequalizer
      zlspectrumequalizer
      zlsplitter
      # keep-sorted end
    ];
  in {
    home.packages = plugins;

    # DAWs only scan ~/Library/Audio/Plug-Ins. Link one format per plugin, best first
    # for Bitwig: CLAP, VST3, VST2, then AU and LV2 (Bitwig loads neither) as a last resort.
    # This runs at activation because picking a format means looking inside the built
    # package, which Nix can't do during evaluation without building it.
    home.activation.linkAudioPlugins = lib.hm.dag.entryAfter ["writeBoundary"] ''
      plugdir="$HOME/Library/Audio/Plug-Ins"

      # Drop links from earlier generations; plugins installed outside Nix are not links into the store
      for dest in CLAP VST3 VST Components LV2; do
        [[ -d $plugdir/$dest ]] || continue
        find "$plugdir/$dest" -maxdepth 1 -type l -lname '/nix/store/*' -print0 |
          while IFS= read -r -d "" link; do run rm $VERBOSE_ARG "$link"; done
      done

      for pkg in ${lib.escapeShellArgs plugins}; do
        for fmt in CLAP:clap VST3:vst3 VST:vst Components:component LV2:lv2; do
          dest=''${fmt%%:*}
          mapfile -d "" bundles < <(find "$pkg" -name "*.''${fmt##*:}" -prune -print0)
          if (( ''${#bundles[@]} )); then
            run mkdir -p "$plugdir/$dest"
            for b in "''${bundles[@]}"; do run ln -sfn $VERBOSE_ARG "$b" "$plugdir/$dest/"; done
            break
          fi
        done
      done
    '';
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
      #"tdr-nova"
      "valhalla-supermassive"
      # keep-sorted end
    ];
  };
}
