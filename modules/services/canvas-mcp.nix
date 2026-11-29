{ inputs, ... }:
{
  flake.modules.nixos.canvas-mcp =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Its dependencies are newer than nixpkgs has, so build from its uv.lock
      workspace = inputs.uv2nix.lib.workspace.loadWorkspace { workspaceRoot = inputs.canvas-mcp; };
      python =
        (pkgs.callPackage inputs.pyproject-nix.build.packages { python = pkgs.python3; }).overrideScope
          (
            lib.composeManyExtensions [
              inputs.pyproject-build-systems.overlays.wheel
              (workspace.mkPyprojectOverlay { sourcePreference = "wheel"; })
            ]
          );
      canvas-mcp = python.mkVirtualEnv "canvas-mcp" workspace.deps.default;
    in
    {
      systemd.services.canvas-mcp = {
        description = "Canvas MCP server";
        wantedBy = [ "multi-user.target" ];
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        environment = {
          ACCESSIBILITY_CHECKERS = "none";
          CANVAS_API_URL = "https://wsu.instructure.com/api/v1";
          CANVAS_ROLE = "student";
          HOME = "/var/lib/canvas-mcp";
          # Cloudflare Access is the gate. No ALLOWED_WRITE_TOOLS, so it's read-only.
          MCP_ALLOW_UNAUTHENTICATED = "true";
          TIMEZONE = "America/Los_Angeles";
        };
        serviceConfig = {
          DynamicUser = true;
          ExecStart = "${canvas-mcp}/bin/canvas-mcp-server --transport streamable-http --host 127.0.0.1 --port 8819";
          NoNewPrivileges = true;
          PrivateTmp = true;
          ProtectHome = true;
          ProtectSystem = "strict";
          Restart = "on-failure";
          StateDirectory = "canvas-mcp";
        };
      };

      # canvas-mcp takes the Canvas token from each request, never its environment.
      # {env.*} is read per request, so the token stays out of Caddy's saved config.
      services.caddy.virtualHosts."http://:8820".extraConfig = ''
        bind 127.0.0.1
        reverse_proxy 127.0.0.1:8819 {
          header_up Host {upstream_hostport}
          header_up X-Canvas-Token {env.CANVAS_API_TOKEN}
        }
      '';
      systemd.services.caddy.serviceConfig.EnvironmentFile =
        config.sops.templates."caddy-canvas.env".path;

      sops = {
        secrets.canvas-api-token = { };
        templates."caddy-canvas.env" = {
          content = "CANVAS_API_TOKEN=${config.sops.placeholder.canvas-api-token}";
          restartUnits = [ "caddy.service" ];
        };
      };
    };
}
