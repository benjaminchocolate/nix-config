{
  flake.modules.homeManager.direnv = {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      config.global = {
        hide_env_diff = true;
        log_filter = "^(un)?load|cache invalidated|Renewed cache|falling back|Falling back";
      };
      # silent = true;
    };
  };
}
