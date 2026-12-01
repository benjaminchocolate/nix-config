{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        applesauce
        aria2
        bashInteractive
        #bat
        #cheat
        #eza
        #fd
        mas
        #navi
        python3
        #ripgrep
        #rsync
        tlrc
        #tree
        #wget
        #wrangler
        #xdg-ninja
        #zoxide
      ];
    };
}
