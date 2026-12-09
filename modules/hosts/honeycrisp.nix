{ inputs, config, ... }:
{
  flake.modules.darwin.honeycrisp =
    { config, ... }:
    let
      user = config.system.primaryUser;
    in
    {
      imports = with inputs.self.modules.darwin; [
        chrony
        defaults
        ds-store-killer
        emacs
        environment
        home-manager
        homebrew
        login-items
        nix
        nix-homebrew
        rex
        security
        shell
        ssh
      ];

      home-manager.users.${user} = {
        imports = with inputs.self.modules.homeManager; [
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
          neovim
          org-sync
          packages
          secrets
          shell
          sparkle
          ssh
          tart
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
    modules = [ config.flake.modules.darwin.honeycrisp ];
  };
}
