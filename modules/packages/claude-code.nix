{
  flake.modules.homeManager.claude-code =
    { config, ... }:
    {
      programs.claude-code = {
        enable = true;
        configDir = "${config.xdg.configHome}/claude";
        settings = {
          # Empty strings hide the Co-Authored-By trailer and the PR footer.
          # Replaces the deprecated includeCoAuthoredBy = false.
          attribution = {
            commit = "";
            pr = "";
          };
          # Temporary: classic renderer until fullscreen scrolling works for me.
          tui = "default";
        };
      };
    };
}
