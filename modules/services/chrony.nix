let
  # Shared by both classes; all support NTS. NixOS treats any name containing "pool" as a pool
  servers = [
    "time.cloudflare.com"
    "nts.netnod.se"
    "ptbtime1.ptb.de"
    "time.dfm.dk"
  ];

  common = ''
    minsources 3
    authselectmode require
    cmdport 0
  '';
in
{
  # The NixOS module also disables systemd-timesyncd
  flake.modules.nixos.chrony = {
    services.chrony = {
      enable = true;
      enableNTS = true;
      inherit servers;
      extraConfig = common;
    };
  };

  # nix-darwin has no chrony module, so this is a hand-written launchd daemon
  flake.modules.darwin.chrony =
    { lib, pkgs, ... }:
    let
      stateDir = "/var/db/chrony";

      conf = pkgs.writeText "chrony.conf" (
        lib.concatMapStrings (s: "server ${s} iburst nts\n") servers
        + common
        + ''
          ntstrustedcerts /etc/ssl/certs/ca-certificates.crt
          driftfile ${stateDir}/chrony.drift
          ntsdumpdir ${stateDir}
          makestep 1.0 3
          rtcsync
        ''
      );
    in
    {
      environment.systemPackages = [ pkgs.chrony ];

      launchd.daemons.chronyd = {
        command = "${pkgs.chrony}/bin/chronyd -n -f ${conf}";
        serviceConfig = {
          KeepAlive = true;
          RunAtLoad = true;
        };
      };

      # Stop timed from setting the clock too; systemsetup prints a harmless error -99
      system.activationScripts.postActivation.text = ''
        /usr/sbin/systemsetup -setusingnetworktime off >/dev/null 2>&1 || true
        if ! /usr/sbin/systemsetup -getusingnetworktime 2>/dev/null | /usr/bin/grep -q Off; then
          echo "warning: network time is still on, so timed and chrony may both set the clock" >&2
        fi
      '';
    };
}
