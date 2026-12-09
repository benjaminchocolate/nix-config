{
  flake.modules.homeManager.packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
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
      # keep-sorted end
    ];
  };
}
