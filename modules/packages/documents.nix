{
  flake.modules.homeManager.packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      mupdf-headless
      # pandoc
      qpdf
      # texlab
      texliveFull
      # tinymist
      # typst
      # keep-sorted end
    ];
  };
}
