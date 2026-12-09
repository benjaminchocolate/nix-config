{
  inputs,
  config,
  ...
}: {
  # Tart VM for Homebrew contributions (`just gala`). "admin" is the Cirrus image's user.
  flake.modules.darwin.gala = {config, ...}: let
    user = config.system.primaryUser;
  in {
    imports = with inputs.self.modules.darwin; [
      # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
      home-manager
      homebrew-dev
      nix
      shell
      # keep-sorted end
    ];

    home-manager.users.${user} = {lib, ...}: {
      imports = with inputs.self.modules.homeManager; [
        # keep-sorted start sticky_comments=no case=no by_regex=['\w.*']
        base
        git
        neovim
        shell
        # keep-sorted end
      ];

      # No signing key inside the VM
      programs.git.settings = {
        commit.gpgsign = lib.mkForce false;
        tag.gpgsign = lib.mkForce false;
      };

      home.stateVersion = "26.05";
    };

    nixpkgs.hostPlatform = "aarch64-darwin";

    networking = {
      hostName = "gala";
      localHostName = "gala";
      computerName = "Gala";
    };

    system.primaryUser = "admin";
    users.users.${user}.home = "/Users/${user}";

    system.stateVersion = 7;
  };

  flake.darwinConfigurations.gala = inputs.nix-darwin.lib.darwinSystem {
    modules = [config.flake.modules.darwin.gala];
  };
}
