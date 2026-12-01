{
  flake.modules.homeManager.ghostty = {
    programs.ghostty = {
      enable = true;
      package = null; # Homebrew cask
      enableZshIntegration = false; # Ghostty auto-injects its own
      settings = {
        font-family = "Atkinson Hyperlegible Mono";
        font-size = 15;
        keybind = [
          "super+alt+left=goto_split:left"
          "super+alt+right=goto_split:right"
        ];
        macos-option-as-alt = true;
        shell-integration-features = "ssh-env,ssh-terminfo";
        theme = "Clear Dark";
      };
    };
  };
}
