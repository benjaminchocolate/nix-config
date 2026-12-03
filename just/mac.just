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
