{
  flake.modules.homeManager.packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      age
      alejandra
      gh
      gitleaks
      gnumake
      just
      mosh
      rclone
      sequoia-sq
      shellcheck
      sops
      typescript-language-server
      uv
      vscode-langservers-extracted
      # keep-sorted end
    ];
  };
}
