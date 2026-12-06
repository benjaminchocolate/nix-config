{
  flake.modules.darwin.login-items =
    { lib, ... }:
    let
      apps = [
        "Hammerspoon 2"
        "Mos"
        "Mail"
        "Claude"
        "Rex"
      ];
    in
    {
      launchd.user.agents.login-apps.serviceConfig = {
        RunAtLoad = true;
        ProgramArguments = [
          "/bin/sh"
          "-c"
          ''
            set -- ${lib.escapeShellArgs apps}
            for a; do
              shift
              /usr/bin/pgrep -xq "$a" && continue
              /usr/bin/open -gj -a "$a"
              set -- "$@" "$a"
            done
            for a; do /usr/bin/osascript -e "tell application \"System Events\" to set visible of process \"$a\" to false"; done
          ''
        ];
      };
    };
}
