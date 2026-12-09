{
  flake.modules.homeManager.packages = {pkgs, ...}: {
    fonts.fontconfig.enable = true;
    home.packages = with pkgs; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      # _0xproto
      atkinson-hyperlegible-mono
      atkinson-hyperlegible-next
      # fira-code
      nerd-fonts.symbols-only
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      # unifont
      # keep-sorted end
    ];
  };
}
