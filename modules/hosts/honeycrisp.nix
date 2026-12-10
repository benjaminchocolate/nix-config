{
  inputs,
  config,
  ...
}: {
  flake.modules.darwin.honeycrisp = {config, ...}: let
    user = config.system.primaryUser;
  in {
    imports = with inputs.self.modules.darwin; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      chrony
      defaults
      ds-store-killer
      emacs
      environment
      home-manager
      homebrew
      login-items
      motu-m-series
      music-production
      nix
      nix-homebrew
      rex
      security
      shell
      ssh
      # keep-sorted end
    ];

    home-manager.users.${user} = {
      imports = with inputs.self.modules.homeManager; [
        # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
        aicommit2
        base
        claude-code
        direnv
        dotfiles
        dtui
        fastfetch
        # ghostty
        git
        mpv
        music-production
        neovim
        org-sync
        packages
        shell
        sparkle
        ssh
        tart
        # keep-sorted end
      ];

      dotfiles.live = [
        "Hammerspoon2"
        "karabiner"
        "rex"
      ];

      home.stateVersion = "26.05";
    };

    nixpkgs.hostPlatform = "aarch64-darwin";

    networking = {
      hostName = "honeycrisp";
      localHostName = "honeycrisp";
      computerName = "Honeycrisp";
    };

    system.primaryUser = "ben";
    users.users.${user}.home = "/Users/${user}";

    system.stateVersion = 7;
  };

  flake.darwinConfigurations.honeycrisp = inputs.nix-darwin.lib.darwinSystem {
    modules = [config.flake.modules.darwin.honeycrisp];
  };
}
