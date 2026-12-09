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
    # Its own setup, not bootstrap.sh: the Cirrus image has passwordless sudo, no TTY and no App Store
    setup=$(cat <<'EOF'
    set -eu
    nix=/nix/var/nix/profiles/default/bin/nix
    repo="$HOME/Developer/nix-config"
    [ -x "$nix" ] || curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
    [ -d "$repo/.git" ] || "$nix" run nixpkgs#git -- clone https://github.com/benjaminchocolate/nix-config.git "$repo"
    system=$("$nix" build --no-link --print-out-paths "$repo#darwinConfigurations.gala.system")
    (cd "$system/etc" && find . ! -type d) | while IFS= read -r f; do
      f=${f#./}
      if [ -e "/etc/$f" ] && [ ! -L "/etc/$f" ]; then sudo mv "/etc/$f" "/etc/$f.before-nix-darwin"; fi
    done
    sudo "$system/sw/bin/darwin-rebuild" switch --flake "$repo#gala"
    EOF
    )
    case {{ action }} in
      build)
        tart pull {{ image }}
        tart clone {{ image }} gala
        up gala
        tart exec gala sh -c "$setup"
        tart stop gala ;;
      update)
        up gala
        tart exec gala zsh -lc 'git -C ~/Developer/nix-config pull --ff-only && sudo darwin-rebuild switch --flake ~/Developer/nix-config#gala'
        tart stop gala ;;
      shell)
        tart get gala-work >/dev/null 2>&1 || tart clone gala gala-work
        up gala-work
        exec tart exec -it gala-work zsh -l ;;
      reset)
        tart stop gala-work 2>/dev/null || true
        tart delete gala-work ;;
      *) echo "Usage: just gala [shell|build|update|reset]" >&2; exit 1 ;;
    esac
