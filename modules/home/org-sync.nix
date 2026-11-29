{
  flake.modules.homeManager.org-sync =
    { config, ... }:
    {
      # Same repo cosmic-crisp's org-mcp syncs. Commits on every change, pulls every minute.
      services.git-sync = {
        enable = true;
        repositories.org = {
          path = "${config.home.homeDirectory}/Developer/org";
          uri = "git@github.com:benjaminchocolate/org.git";
          interval = 60;
        };
      };
    };
}
