# List recipes
default:
    @just --list

server := "cosmic-crisp"

# Evaluate every host without building or touching any machine
check:
    #!/usr/bin/env bash
    set -euo pipefail
    # Flakes only see tracked files, so a new module does nothing until it's added
    untracked=$(git ls-files --others --exclude-standard -- modules pkgs config secrets)
    if [[ -n $untracked ]]; then
      echo "Untracked, so the flake ignores them (git add to include):"
      sed 's/^/  /' <<<"$untracked"
    fi
    status=0
    for kind in darwinConfigurations nixosConfigurations; do
      hosts=$(nix eval --raw ".#$kind" --apply 'h: toString (builtins.attrNames h)' 2>/dev/null)
      for host in $hosts; do
        if nix eval --raw ".#$kind.$host.config.system.build.toplevel.drvPath" >/dev/null; then
          echo "ok    $host"
        else
          echo "FAIL  $host"
          status=1
        fi
      done
    done
    exit $status

# Apply a host's config and keep it: just switch cosmic-crisp
switch host:
    @just _{{ host }} switch

# Try a host's config without keeping it: just test honeycrisp
test host:
    @just _{{ host }} test

# Go back to the previous generation: just rollback cosmic-crisp
rollback host:
    @just _{{ host }} rollback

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
    nix run .#nixos-rebuild -- {{ if action == "rollback" { "switch --rollback" } else { action } }} --no-reexec --flake .#cosmic-crisp --target-host {{ server }} --build-host {{ server }}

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

# APFS-compress folders that only change on upgrades; skips files already compressed or that don't shrink
compress:
    applesauce compress /Applications "$HOME/Applications" >/dev/null

# Check the Xcode Command Line Tools: path, version, pending update
clt:
    #!/usr/bin/env bash
    dir=$(xcode-select -p 2>/dev/null)
    if [[ -z $dir || ! -x $dir/usr/bin/git ]]; then
      echo "Broken or missing (${dir:-no developer path}). Run: just clt-fix"
      exit 1
    fi
    echo "Path:    $dir"
    echo "Version: $(pkgutil --pkg-info=com.apple.pkg.CLTools_Executables 2>/dev/null | awk '/^version/ {print $2}')"
    if softwareupdate --list 2>&1 | grep -q 'Label: Command Line Tools'; then
      echo "Update available. Run: just clt-fix"
    else
      echo "Up to date"
    fi

# Reinstall the newest Command Line Tools (fixes "invalid active developer path")
[confirm("Delete /Library/Developer/CommandLineTools and reinstall it?")]
clt-fix:
    #!/usr/bin/env bash
    set -euo pipefail
    marker=/tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress
    touch "$marker" # makes Software Update offer the tools even when they're installed
    trap 'rm -f "$marker"' EXIT
    label=$(softwareupdate --list 2>/dev/null | awk -F': ' '/Label: Command Line Tools/ {print $2}' | sort -V | tail -1)
    if [[ -z $label ]]; then
      echo "Software Update offers no Command Line Tools. Try: xcode-select --install"
      exit 1
    fi
    echo "Installing $label"
    sudo rm -rf /Library/Developer/CommandLineTools
    sudo softwareupdate --install "$label"
    sudo xcode-select --reset

# List org.nixos launchd plists the current generation didn't build (leftovers from renames)
audit-launchd:
    #!/usr/bin/env bash
    for pair in \
      "/Library/LaunchDaemons:/run/current-system/Library/LaunchDaemons" \
      "/Library/LaunchAgents:/run/current-system/Library/LaunchAgents" \
      "$HOME/Library/LaunchAgents:/run/current-system/user/Library/LaunchAgents"; do
      live=${pair%%:*}; gen=${pair#*:}
      for f in "$live"/org.nixos.*.plist; do
        [[ -e $f ]] || continue
        n=$(basename "$f")
        if [[ ! -e $gen/$n ]]; then echo "stale: $f"
        elif ! cmp -s "$f" "$gen/$n"; then echo "changed: $f"; fi
      done
    done
