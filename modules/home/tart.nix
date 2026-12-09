{
  flake.modules.homeManager.tart = {
    config,
    lib,
    pkgs,
    ...
  }: let
    home = "${config.xdg.dataHome}/tart";
  in {
    home = {
      # bin/ only, so tart.app isn't linked into ~/Applications
      packages = [
        (pkgs.runCommand "tart-cli" {} ''
          mkdir -p $out/bin
          ln -s ${lib.getExe pkgs.tart} $out/bin/tart
        '')
        pkgs.softnet
      ];
      sessionVariables.TART_HOME = home;

      # Keep tens of GB of VMs out of Time Machine
      activation.tartBackupExclusion = lib.hm.dag.entryAfter ["writeBoundary"] ''
        run mkdir -p "${home}"
        run /usr/bin/tmutil addexclusion "${home}"
      '';
    };
  };
}
