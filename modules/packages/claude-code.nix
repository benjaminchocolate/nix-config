{
  flake.modules.homeManager.claude-code = {
    programs.claude-code = {
      enable = true;
      settings = {
        # Empty strings hide the Co-Authored-By trailer and the PR footer.
        # Replaces the deprecated includeCoAuthoredBy = false.
        attribution = {
          commit = "";
          pr = "";
        };
      };
    };
  };
}
