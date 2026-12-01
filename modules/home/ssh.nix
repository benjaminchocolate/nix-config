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
        "github.com" = {
          IdentityFile = "~/.ssh/id_ed25519";
          IdentitiesOnly = "yes";
        };
      };
    };
  };

  # launchd jobs like git-sync can't answer the host key prompt.
  # Key from https://api.github.com/meta
  flake.modules.darwin.ssh = {
    programs.ssh.knownHosts."github.com".publicKey =
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
  };
}
