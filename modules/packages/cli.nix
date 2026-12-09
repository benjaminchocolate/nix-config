{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        _7zz-rar
        applesauce
        aria2
        bashInteractive
        # cheat
        # fd
        mas
        # navi
        python3
        # rsync
        tlrc
        tree
        wget
        # wrangler
        xdg-ninja
      ];
    };
}
