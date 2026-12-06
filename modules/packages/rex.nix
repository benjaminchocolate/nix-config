{
  flake.modules.darwin.rex =
    { config, pkgs, ... }:
    let
      user = config.system.primaryUser;
    in
    {
      homebrew.casks = [ "rex-app" ];

      home-manager.users.${user} = {
        # The cask doesn't link the CLI, which the hook and skill below need
        home.packages = [
          (pkgs.runCommand "rex-cli" { } ''
            mkdir -p $out/bin
            ln -s "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex" $out/bin/rex
          '')
          pkgs.atkinson-hyperlegible-mono
        ];

        targets.darwin.defaults."com.superlogical.rex" = {
          "Workspace.terminalFontName" = "Atkinson Hyperlegible Mono";
          "Workspace.terminalFontPointSize" = 15;
          "Workspace.showsWindowOnLaunch" = false; # login-apps starts it in the background
        };

        programs.claude-code = {
          settings = {
            agentPushNotifEnabled = true;
            inputNeededNotifEnabled = true;
            hooks.SessionStart = [
              {
                hooks = [
                  {
                    type = "command";
                    command = "/bin/sh -c 'rex __internal session-start --agent claude --feature-session-naming=false 2>/dev/null || true'";
                    timeout = 5;
                  }
                ];
              }
            ];
          };

          # From `rex skill setup`, which can't write to the Nix store
          skills.rex = ''
            ---
            name: rex
            description: Use the rex CLI to manage Rex sessions, open tabs, arrange panes, run commands, inspect terminal output, and control connected Rex apps.
            metadata:
              rex-stub: "2"
            ---
            <!-- Installed by "rex skill setup". Remove it with "rex skill remove". -->

            Run `rex __internal skill --feature-session-naming=false` and follow the guide it prints. The guide comes from
            the installed Rex CLI, so it describes the commands available in that version.

            If the command fails, the installed Rex version predates the guide. Start with
            `rex whoami --json`, then use `rex --help` and `rex COMMAND --help`.
          '';
        };
      };
    };
}
