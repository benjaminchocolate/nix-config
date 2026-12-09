{inputs, ...}: {
  imports = [inputs.git-hooks.flakeModule];

  perSystem = {
    config,
    pkgs,
    system,
    ...
  }: {
    pre-commit.settings.hooks = {
      gitleaks.enable = true;
      statix.enable = true;
      treefmt = {
        enable = true;
        package = config.treefmt.build.wrapper;
      };
      readme = {
        enable = true;
        name = "update README";
        entry = pkgs.lib.getExe (pkgs.callPackage ../../pkgs/update-readme.nix {});
        pass_filenames = false;
      };
      # Drafts the message, then git opens the editor on it. pre-commit passes the
      # commit source in an env var, not as the argument aicommit2 checks to skip -m.
      # A failed draft (no config yet, expired claude login) never blocks the commit.
      aicommit2 = {
        enable = inputs.aicommit2.packages ? ${system};
        name = "draft commit message";
        entry = toString (
          pkgs.writeShellScript "aicommit2-hook" ''
            # prek runs hooks in a 0-column terminal, where aicommit2's spinner
            # redraws forever (full CPU, prek buffering it past 1 GB)
            [ -t 1 ] && ${pkgs.coreutils}/bin/stty cols 100 <&1 2>/dev/null
            ${
              pkgs.lib.getExe inputs.aicommit2.packages.${system}.default
            } --hook-mode "$1" ''${PRE_COMMIT_COMMIT_MSG_SOURCE:+"$PRE_COMMIT_COMMIT_MSG_SOURCE"} ||
              echo "aicommit2 failed, so write the message yourself" >&2
          ''
        );
        stages = ["prepare-commit-msg"];
        always_run = true;
      };
    };

    devShells.default = pkgs.mkShellNoCC {
      inherit (config.pre-commit) shellHook;
      packages = config.pre-commit.settings.enabledPackages;
    };
  };
}
