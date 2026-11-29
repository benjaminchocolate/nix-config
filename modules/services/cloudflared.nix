{
  flake.modules.nixos.cloudflared =
    { config, ... }:
    {
      # Everything the tunnel exposes. Cloudflare Access guards each hostname,
      # and the services only listen on localhost, so this is the only way in.
      services.cloudflared = {
        enable = true;
        tunnels."121e040d-306b-49c2-b0e5-8449d19c88c4" = {
          credentialsFile = config.sops.secrets.cloudflared-tunnel.path;
          default = "http_status:404";
          ingress = {
            "canvas-mcp.carpenterlab.dev" = "http://127.0.0.1:8820";
            "org-mcp.carpenterlab.dev" = "http://127.0.0.1:8811";
          };
        };
      };

      sops.secrets.cloudflared-tunnel = { };
    };
}
