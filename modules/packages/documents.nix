{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        mupdf-headless
        # pandoc
        qpdf
        # texlab
        texliveFull
        # tinymist
        # typst
      ];
    };
}
