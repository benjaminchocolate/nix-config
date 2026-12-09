{
  flake.modules.homeManager.packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      ffmpeg
      imagemagick
      yt-dlp
      # keep-sorted end
    ];
  };
}
