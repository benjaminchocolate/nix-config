# nix-config

Nix configuration for my Macs (nix-darwin) and Linux machines (NixOS) on Determinate Nix. `README.org` shows the file tree and flake inputs.

## Hosts

| Host | What it is | How it is applied |
|---|---|---|
| honeycrisp | This Mac, nix-darwin, nixpkgs-unstable | `just switch honeycrisp`, runs locally |
| cosmic-crisp | Remote NixOS server, nixpkgs-stable (`nixos-26.11`) | `just switch cosmic-crisp` builds and switches on the server over SSH as root |
| gala | Throwaway macOS VM in tart | `just gala update`. Never switch it from this Mac: that turns this Mac into the VM |
| sunflare | Gaming PC, not installed, no flake output yet | Not applied |

## Layout: the dendritic pattern

- `flake.nix` hands all of `modules/` to `import-tree`. Every `.nix` file there is a flake-parts module and is loaded automatically. There is no central import list.
- A feature file defines `flake.modules.<class>.<name>` (class: `nixos`, `darwin` or `homeManager`). A host turns it on by adding `<name>` to the `imports` in its file in `modules/hosts/`. One file can define the same feature for several classes.
- Where things go: `services/` (server daemons, mostly cosmic-crisp), `darwin/` (macOS system), `home/` (home-manager), `packages/` (package sets), `flake/` (flake-level wiring, dev shell, pre-commit).
- `config/` holds app configs that are linked live into place. They are not copied into the store.
- **Flakes only see files git tracks.** A new file does nothing until it is `git add`ed. `just check` lists untracked files.

## Checking a change

1. `just check`: evaluates every host. Builds nothing, touches no machine, takes seconds. Run it after every change.
2. Look up options with the mcp-nixos tools instead of guessing. cosmic-crisp is on the stable channel, so check that the option or package exists there.
3. `just test`, `just switch` and `just rollback` change a running machine. Do not run one until I say yes to that run in this conversation.

## Rules

- **Never leave a machine in a state that I must fix.** I can leave the chat at any moment. Anything that changes a running system (switch, test, rollback, upgrade, sudo, brew, ssh, tart) needs my explicit yes for that specific run. `.claude/settings.json` enforces this with "ask" rules. Do not try to work around them.
- Before you propose SSH, firewall, network or user changes on cosmic-crisp, think about lockout. If a change can lock me out, say how I get back in.
- Secrets are encrypted with sops in the private `nix-secrets` repo (the `nix-secrets` flake input), not in this repo. You cannot decrypt them, and you must never write plaintext secrets into the repo. To add a secret, tell me what to put in the file and reference it with `config.sops.secrets.<name>`.
- Do not hand-edit the `#+RESULTS:` blocks in `README.org`. The pre-commit hook regenerates them.
- Pre-commit runs gitleaks, statix and treefmt (alejandra for Nix, plus shfmt, just, biome, taplo, yamlfmt and keep-sorted). Format everything with `nix fmt`. To keep a new list sorted, copy the keep-sorted marker comments from an existing list.
- Comments explain *why*, briefly, as in the existing files.
- When I ask for a commit, make one. Do not commit otherwise. Messages are short and imperative, with no body unless needed: `Set up chrony`, `Update macOS defaults`.
