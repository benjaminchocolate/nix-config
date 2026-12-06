{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        applesauce
        aria2
        bashInteractive
        #cheat
        #fd
        mas
        #navi
        python3
        #rsync
        tlrc
        tree
        wget
        #wrangler
        xdg-ninja
        _7zz-rar
      ];
    };
}
