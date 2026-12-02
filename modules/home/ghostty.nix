{
  flake.modules.homeManager.ghostty = {
    programs.ghostty = {
      enable = true;
      package = null; # Homebrew cask
      # Sourced from .zshrc. Ghostty's auto-injection swaps ZDOTDIR, and
      # /etc/zshenv sets ZDOTDIR back, so the injected script never loads.
      enableZshIntegration = true;
      settings = {
        font-family = "Atkinson Hyperlegible Mono";
        font-size = 15;
        keybind = [
          "super+alt+left=goto_split:left"
          "super+alt+right=goto_split:right"
        ];
        macos-option-as-alt = true;
        shell-integration = "none"; # no auto-injection; see enableZshIntegration
        shell-integration-features = "ssh-env,ssh-terminfo";
        theme = "Clear Dark";
      };
    };
  };
}
