{
  flake.modules.homeManager.ssh = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          AddKeysToAgent = "yes";
          IgnoreUnknown = "UseKeychain"; # only Apple's ssh knows UseKeychain
          UseKeychain = "yes";
        };
        "cosmic-crisp" = {
          HostName = "carpenterlab.dev";
          User = "root";
          IdentityFile = "~/.ssh/id_ed25519";
          IdentitiesOnly = "yes";
        };
        "hanfordhistory.com" = {
          IdentityFile = "~/.ssh/id_ed25519_hhp";
          IdentitiesOnly = "yes";
        };
        "github.com" = {
          IdentityFile = "~/.ssh/id_ed25519";
          IdentitiesOnly = "yes";
        };
      };
    };

    # git commit signing runs ssh-keygen, which ignores ssh_config, so
    # nothing loads the key into the agent after a reboot. Do it at login.
    launchd.agents.ssh-add-keychain = {
      enable = true;
      config = {
        ProgramArguments = [
          "/usr/bin/ssh-add"
          "--apple-load-keychain"
          "-q"
        ];
        RunAtLoad = true;
      };
    };
  };

  # launchd jobs like git-sync can't answer the host key prompt.
  flake.modules.darwin.ssh = {
    programs.ssh.knownHosts = {
      # From https://api.github.com/meta
      "github.com".publicKey =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
      # Checked: ssh-to-age of this key matches server_cosmic-crisp in .sops.yaml
      "carpenterlab.dev".publicKey =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIj8hYqkf79hbPomZH86G39gdsXqS4L+zMtEE/5dQ9Hj";
      # HHP
      "hanfordhistory.com".publicKey =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIpZEGK+qvOUsWoA/ybfo7xMUjQP4dkiMa8q+hZasPrY";
    };
  };
}
