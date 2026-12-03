server := "cosmic-crisp"

# Apply a host's config and keep it: just switch cosmic-crisp
switch host:
    @just _{{host}} switch

# Try a host's config without keeping it: just test honeycrisp
test host:
    @just _{{host}} test

# Go back to the previous generation: just rollback cosmic-crisp
rollback host:
    @just _{{host}} rollback

# Update flake.lock only. Nothing changes until you switch.
update:
    #!/usr/bin/env bash
    set -euo pipefail
    # gh's token raises GitHub's rate limit; without one, update anyway
    if token=$(gh auth token 2>/dev/null); then
        export NIX_CONFIG="access-tokens = github.com=$token"
    fi
    nix flake update

# Upgrade everything: Nix itself, flake inputs, Homebrew, both hosts
upgrade:
    sudo determinate-nixd upgrade
    @just update
    @just switch honeycrisp
    brew update
    brew upgrade --greedy
    brew cleanup --prune=7
    @just compress
    @just switch cosmic-crisp

# macOS has no "test", so test only builds the config
_honeycrisp action:
    {{ if action == "test" { "darwin-rebuild build" } else if action == "rollback" { "sudo darwin-rebuild switch --rollback" } else { "sudo darwin-rebuild switch" } }} --flake .#honeycrisp
    @{{ if action == "test" { "true" } else { "just audit-launchd" } }}

# Build only: switching here would turn this Mac into the VM. Use just gala update.
_gala action:
    {{ if action == "test" { "darwin-rebuild build --flake .#gala" } else { error("gala only supports test") } }}

_cosmic-crisp action:
    nix run .#nixos-rebuild -- {{ if action == "rollback" { "switch --rollback" } else { action } }} --no-reexec --flake .#cosmic-crisp --target-host {{server}} --build-host {{server}}
