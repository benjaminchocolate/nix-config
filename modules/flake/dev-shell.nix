{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      formatter = pkgs.nixfmt-tree;

      pre-commit.settings.hooks = {
        gitleaks.enable = true;
        nixfmt.enable = true;
        readme = {
          enable = true;
          name = "update README";
          entry = pkgs.lib.getExe (pkgs.callPackage ../../pkgs/update-readme.nix { });
          pass_filenames = false;
        };
        # Drafts the message, then git opens the editor on it. pre-commit passes the
        # commit source in an env var, not as the argument aicommit2 checks to skip -m.
        aicommit2 = {
          enable = inputs.aicommit2.packages ? ${system};
          name = "draft commit message";
          entry = toString (
            pkgs.writeShellScript "aicommit2-hook" ''
              exec ${
                pkgs.lib.getExe inputs.aicommit2.packages.${system}.default
              } --hook-mode "$1" ''${PRE_COMMIT_COMMIT_MSG_SOURCE:+"$PRE_COMMIT_COMMIT_MSG_SOURCE"}
            ''
          );
          stages = [ "prepare-commit-msg" ];
          always_run = true;
        };
      };

      devShells.default = pkgs.mkShellNoCC {
        inherit (config.pre-commit) shellHook;
        packages = config.pre-commit.settings.enabledPackages;
      };
    };
}
