{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      fonts.fontconfig.enable = true;
      home.packages = with pkgs; [
        atkinson-hyperlegible-mono
        atkinson-hyperlegible-next
        nerd-fonts.symbols-only
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        # _0xproto
        # fira-code
        # unifont
      ];
    };
}
