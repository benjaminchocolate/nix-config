image := "ghcr.io/cirruslabs/macos-golden-gate-base:latest"

# The gala VM: just gala (shell in a throwaway clone) | build | update | reset
gala action="shell":
    #!/usr/bin/env bash
    set -euo pipefail
    up() { # tart exec only answers once the guest agent is up
      tart exec "$1" true 2>/dev/null && return
      nohup tart run --no-graphics "$1" >/dev/null 2>&1 &
      until tart exec "$1" true 2>/dev/null; do sleep 2; done
    }
    case {{action}} in
      build)
        tart pull {{image}}
        tart clone {{image}} gala
        up gala
        tart exec gala sh -c 'curl -fsSL https://raw.githubusercontent.com/benjaminchocolate/nix-config/main/bootstrap.sh | sh -s -- gala'
        tart stop gala ;;
      update)
        up gala
        tart exec gala zsh -lc 'git -C /etc/nix-darwin pull --ff-only && sudo darwin-rebuild switch --flake /etc/nix-darwin#gala'
        tart stop gala ;;
      shell)
        tart get gala-work >/dev/null 2>&1 || tart clone gala gala-work
        up gala-work
        exec tart exec -it gala-work zsh -l ;;
      reset)
        tart stop gala-work 2>/dev/null || true
        tart delete gala-work ;;
      *) echo "Usage: just gala [build|update|reset]" >&2; exit 1 ;;
    esac
