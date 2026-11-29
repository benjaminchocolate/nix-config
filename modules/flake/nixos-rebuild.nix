{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      # Built with Determinate's Nix, so it understands my nix.conf
      packages.nixos-rebuild = pkgs.nixos-rebuild-ng.override {
        nix = inputs.determinate.inputs.nix.packages.${system}.default;
      };
    };
}
