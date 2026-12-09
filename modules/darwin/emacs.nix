{ inputs, ... }:
{
  flake.modules.darwin.emacs =
    { config, pkgs, ... }:
    let
      user = config.system.primaryUser;
    in
    {
      nix-homebrew.taps."d12frosted/homebrew-emacs-plus" = inputs.homebrew-emacs-plus;

      environment.systemPackages = [
        pkgs.jre # the languagetool package runs its jars with `java` from PATH, not this wrapper's JRE
        pkgs.languagetool # init.el finds the jars through this command
        pkgs.nixd # eglot's Nix language server
      ];

      homebrew = {
        brews = [
          # pdf-tools needs these to build epdfinfo:
          # "autoconf"
          # "automake"
          # "pkg-config"
          # "poppler"
        ];

        casks = [
          {
            name = "d12frosted/emacs-plus/emacs-plus-app";
            greedy = true;
          }
        ];
      };

      home-manager.users.${user} = {
        dotfiles.live = [ "emacs" ];

        xdg.configFile."emacs-plus/build.yml".text = ''
          icon: liquid-glass
        '';

        # Every nixpkgs tree-sitter grammar, where early-init.el's treesit-extra-load-path looks
        xdg.dataFile."emacs/tree-sitter".source =
          "${pkgs.emacsPackages.treesit-grammars.with-all-grammars}/lib";

        launchd.agents.emacs-daemon = {
          enable = true;
          config = {
            ProgramArguments = [
              "/opt/homebrew/bin/emacs"
              "--fg-daemon"
            ];
            EnvironmentVariables = config.launchd.user.envVariables // {
              EMACS_LAUNCHD = "1";
            };
            KeepAlive = true;
            ProcessType = "Interactive";
            RunAtLoad = true;
            StandardErrorPath = "/tmp/emacs-daemon.log";
            StandardOutPath = "/tmp/emacs-daemon.log";
          };
        };
      };
    };
}
