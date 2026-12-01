{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      fonts.fontconfig.enable = true;
      home.packages = with pkgs; [
        # _0xproto
        atkinson-hyperlegible-mono
        atkinson-hyperlegible-next
        # fira-code
        nerd-fonts.symbols-only
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        # powerline-symbols

        # unifont
      ];
    };
}
