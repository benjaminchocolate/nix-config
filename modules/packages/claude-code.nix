{
  flake.modules.homeManager.claude-code = {
    config,
    lib,
    ...
  }: {
    # The desktop app and Claude Code hardcode ~/.claude/state for Remote Control
    # and ignore CLAUDE_CONFIG_DIR, so clear it on every switch.
    home.activation.removeDotClaude = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run rm -rf "$HOME/.claude"
    '';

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
        # Temporary: classic renderer until fullscreen scrolling works for me
        tui = "default";
        # Built-in style; the value must match the name's letter case
        outputStyle = "Concise";
      };
    };
  };
}
