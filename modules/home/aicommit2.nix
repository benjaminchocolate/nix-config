{ inputs, ... }:
{
  # Drafts commit messages with the claude CLI, so it runs on the Pro plan, not API tokens
  flake.modules.homeManager.aicommit2 =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dir = "${config.xdg.configHome}/aicommit2";
    in
    {
      home.packages = [ inputs.aicommit2.packages.${pkgs.stdenv.hostPlatform.system}.default ];

      # Read-only from the store, so `aicommit2 config set` fails: change it here
      xdg.configFile."aicommit2/config.ini".text = lib.generators.toINIWithGlobalSection { } {
        globalSection = {
          disableLowerCase = true; # otherwise "Set up chrony" becomes "set up chrony"
          generate = 1;
          includeBody = false;
          logging = false;
          maxLength = 50;
          systemPromptPath = "${dir}/prompt.txt"; # no plain type: an empty type means conventional
          useStats = false;
        };
        sections.CLAUDE_CODE.model = "haiku"; # each commit uses Pro plan quota
      };

      # Any colon in the subject is read as a conventional "type:" and cut before it
      xdg.configFile."aicommit2/prompt.txt".text = ''
        Write a git commit message for the diff.
        - Subject only: imperative mood ("Add", "Fix", "Replace"), capitalized,
          no trailing period, at most {maxLength} characters.
        - It completes "If applied, this commit will ...".
        - Name what changed (host, module, service) so the log is searchable.
        - No "feat:"/"fix:" prefix and no colon anywhere: plain words only.
        Examples: "Set up chrony", "Update macOS defaults", "Move CLI tools from Homebrew to Nix".
      '';
    };
}
