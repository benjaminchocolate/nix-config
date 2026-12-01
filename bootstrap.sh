#!/bin/sh
# New Mac: curl -fsSL https://raw.githubusercontent.com/benjaminchocolate/nix-config/main/bootstrap.sh | sh
# Another Mac host: ... | sh -s -- <host>
# Safe to run again after a failure: each step skips what's already done.

# All in a function, so sh reads the whole script before running any of it
main() {
  set -eu
  host=${1:-honeycrisp}
  repo="$HOME/Developer/nix-config"
  nix=/nix/var/nix/profiles/default/bin/nix

  # 1. Full Disk Access: the switch writes settings macOS protects.
  # Only a terminal with it can read TCC.db.
  if ! head -c 1 "/Library/Application Support/com.apple.TCC/TCC.db" >/dev/null 2>&1; then
    open "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
    echo "Give this terminal app Full Disk Access, let it quit and reopen, then run this again."
    exit 1
  fi

  # 2. Command Line Tools: Homebrew needs them, and they bring git
  if ! xcode-select -p >/dev/null 2>&1; then
    xcode-select --install 2>/dev/null || true # fails if the installer is already open
    echo "Waiting for the Command Line Tools installer to finish..."
    until xcode-select -p >/dev/null 2>&1; do sleep 5; done
  fi

  # 3. Determinate Nix
  if [ ! -x "$nix" ]; then
    curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
    [ -x "$nix" ] || {
      echo "Nix didn't install. Run this again." >&2
      exit 1
    }
  fi

  # 4. This repo: fetch over HTTPS (no SSH key yet), push over SSH
  if [ ! -d "$repo/.git" ]; then
    git clone https://github.com/benjaminchocolate/nix-config.git "$repo"
    git -C "$repo" remote set-url --push origin git@github.com:benjaminchocolate/nix-config.git
  fi

  # 5. masApps fail when the App Store is signed out
  open -a "App Store"
  printf 'Sign in to the App Store, then press Enter... '
  read -r _ </dev/tty

  # 6. Build before touching /etc, with the nix-darwin pinned in flake.lock
  system=$("$nix" build --no-link --print-out-paths "$repo#darwinConfigurations.$host.system")

  # 7. nix-darwin won't replace /etc files it didn't make, and the Nix installer edits some.
  # They go to the Trash, where a drag back to /etc restores them. Step 1 grants the access.
  (cd "$system/etc" && find . ! -type d) | while IFS= read -r f; do
    f=${f#./}
    if [ -e "/etc/$f" ] && [ ! -L "/etc/$f" ]; then
      trashed="$HOME/.Trash/$(basename "$f").before-nix-darwin"
      sudo mv "/etc/$f" "$trashed"
      sudo chown "$(id -un)" "$trashed"
    fi
  done

  # 8. First switch: Homebrew, apps, settings, dotfiles
  sudo "$system/sw/bin/darwin-rebuild" switch --flake "$repo#$host"

  # 9. Only this script needed Terminal's access. Ghostty is the terminal from here on.
  if [ "${TERM_PROGRAM:-}" = Apple_Terminal ]; then
    for service in SystemPolicyAllFiles SystemPolicyAppBundles; do
      tccutil reset "$service" com.apple.Terminal >/dev/null ||
        echo "Remove Terminal from $service in System Settings > Privacy & Security"
    done
  fi

  cat <<'DONE'

Done. Still by hand, in this order:
  1. Restore ~/.ssh/id_ed25519 and id_ed25519.pub, then:
       chmod 600 ~/.ssh/id_ed25519 && ssh-add --apple-use-keychain ~/.ssh/id_ed25519
  2. Restore ~/.config/sops/age/keys.txt from your password manager
  3. gh auth login
  4. System Settings > Privacy & Security: allow the Karabiner, BlackHole and MOTU
     extensions, then Accessibility and Input Monitoring for Hammerspoon, Karabiner,
     neru and Mos. Give Ghostty Full Disk Access too.
  5. cd ~/Developer/nix-config && direnv allow
DONE
}

main "$@"
