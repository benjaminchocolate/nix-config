{ inputs, ... }:
{
  flake.modules.nixos.org-mcp =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      home = "/var/lib/org-mcp";
      notes = "${home}/notes";
      repo = "git@github.com:benjaminchocolate/org.git";
      socket = "/run/org-mcp/server";

      # Unstable: stable's org-mcp snapshot is a year old
      unstable = inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
      emacs = unstable.emacs-nox.pkgs.withPackages (epkgs: [ epkgs.org-mcp ]);
      mcp-server-lib = unstable.emacsPackages.mcp-server-lib;
      stdio = "${mcp-server-lib}/share/emacs/site-lisp/elpa/mcp-server-lib-${mcp-server-lib.version}/emacs-mcp-stdio.sh";

      init = pkgs.writeText "org-mcp-init.el" ''
        ;;; -*- lexical-binding: t -*-
        ;; Nothing but the notes may land in the repo
        (setq make-backup-files nil
              auto-save-default nil
              create-lockfiles nil)
        ;; git-sync rewrites files under open buffers
        (global-auto-revert-mode 1)

        (require 'org-mcp)
        (require 'mcp-server-lib-commands) ; -Q skips the autoload for mcp-server-lib-start
        (load "${../../config/emacs/org-tags.el}" nil t)
        (setq org-directory "${notes}/")

        ;; Like my Mac: every .org file is an agenda file. Rescan for new ones.
        (run-with-timer 0 60
                        (lambda ()
                          (when (file-directory-p org-directory)
                            (setq org-mcp-allowed-files
                                  (directory-files-recursively org-directory "\\.org\\'")
                                  org-agenda-files org-mcp-allowed-files))))

        (mcp-server-lib-start)
      '';

      service = {
        environment.TZ = "America/Los_Angeles"; # so the agenda's "today" is mine
        serviceConfig = {
          User = "org-mcp";
          Group = "org-mcp";
        };
      };
      git = lib.recursiveUpdate service {
        environment = {
          GIT_AUTHOR_NAME = "org-mcp";
          GIT_AUTHOR_EMAIL = "org-mcp@cosmic-crisp";
          GIT_COMMITTER_NAME = "org-mcp";
          GIT_COMMITTER_EMAIL = "org-mcp@cosmic-crisp";
          GIT_SSH_COMMAND = "ssh -i ${config.sops.secrets.org-deploy-key.path} -o IdentitiesOnly=yes";
        };
        path = [
          pkgs.git
          pkgs.openssh
        ];
      };
    in
    {
      users.users.org-mcp = {
        isSystemUser = true;
        group = "org-mcp";
        inherit home;
        createHome = true;
      };
      users.groups.org-mcp = { };

      sops.secrets.org-deploy-key.owner = "org-mcp";
      programs.ssh.knownHosts."github.com".publicKey =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";

      systemd.services = {
        org-mcp-clone = lib.recursiveUpdate git {
          description = "Clone the org notes repo";
          wantedBy = [ "multi-user.target" ];
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          unitConfig.ConditionPathExists = "!${notes}/.git";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          # git-sync only touches branches that opt in
          script = ''
            git clone ${repo} ${notes}
            git -C ${notes} config branch.main.sync true
            git -C ${notes} config branch.main.syncNewFiles true
          '';
        };

        # Commits and pushes on every change, pulls every minute. Stops on a conflict.
        org-mcp-sync = lib.recursiveUpdate git {
          description = "Sync the org notes repo";
          wantedBy = [ "multi-user.target" ];
          after = [ "org-mcp-clone.service" ];
          wants = [ "org-mcp-clone.service" ];
          environment = {
            GIT_SYNC_COMMAND = "${pkgs.git-sync}/bin/git-sync";
            GIT_SYNC_DIRECTORY = notes;
            GIT_SYNC_INTERVAL = "60";
            GIT_SYNC_REPOSITORY = repo;
          };
          serviceConfig = {
            ExecStart = "${pkgs.git-sync}/bin/git-sync-on-inotify";
            Restart = "on-failure";
          };
        };

        org-mcp-emacs = lib.recursiveUpdate service {
          description = "Emacs for org-mcp";
          wantedBy = [ "multi-user.target" ];
          after = [ "org-mcp-clone.service" ];
          wants = [ "org-mcp-clone.service" ];
          serviceConfig = {
            Type = "notify";
            ExecStart = "${emacs}/bin/emacs --fg-daemon=${socket} -Q -l ${init}";
            Restart = "on-failure";
            RuntimeDirectory = "org-mcp";
            RuntimeDirectoryMode = "0700"; # Emacs refuses a socket directory others can read
          };
        };

        org-mcp = lib.recursiveUpdate service {
          description = "org-mcp over HTTP";
          wantedBy = [ "multi-user.target" ];
          after = [ "org-mcp-emacs.service" ];
          requires = [ "org-mcp-emacs.service" ];
          path = [ emacs ]; # emacsclient
          serviceConfig = {
            ExecStart = lib.escapeShellArgs [
              "${pkgs.mcp-proxy}/bin/mcp-proxy"
              "--host=127.0.0.1"
              "--port=8811"
              "--pass-environment"
              "--"
              "${pkgs.bash}/bin/bash"
              stdio
              "--socket=${socket}"
              "--server-id=org-mcp"
              "--init-function=org-mcp-enable"
              "--stop-function=org-mcp-disable"
            ];
            PrivateTmp = true;
            Restart = "on-failure";
          };
        };
      };
    };
}
