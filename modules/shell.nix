{
  flake.modules.homeManager.shell =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cache = "${config.xdg.cacheHome}/zsh";
    in
    {
      programs.zsh = {
        enable = true;
        package = null; # macOS's /bin/zsh is the login shell

        history = {
          path = "${config.xdg.stateHome}/zsh/history";
          # Lines that look like they hold a secret are never saved.
          # A leading space also skips saving (ignoreSpace, on by default).
          ignorePatterns = [
            "*_TOKEN=*"
            "*_KEY=*"
            "*PASSWORD*"
            "*Bearer *"
          ];
        };

        completionInit = ''
          mkdir -p "${cache}"
          autoload -Uz compinit
          compinit -d "${cache}/zcompdump-$ZSH_VERSION"
          zstyle ':completion:*' cache-path "${cache}/zcompcache"
          zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
          zstyle ':completion:*' menu select
        '';

        setOptions = [ "INTERACTIVE_COMMENTS" ];
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        historySubstringSearch.enable = true;

        profileExtra = ''eval "$(/opt/homebrew/bin/brew shellenv)"'';

        shellAliases = {
          python = "python3";
          wget = "wget --hsts-file=${config.xdg.stateHome}/wget-hsts";
        };
      };

      # ZDOTDIR comes from /etc/zshenv (darwin/environment.nix), so the ~/.zshenv
      # that only points zsh at ~/.config/zsh isn't needed
      home.file.".zshenv".enable = false;

      programs.zsh.initContent = ''
        scp() { print -u2 "scp is masked: use sftp (or 'command scp')"; return 1; }

        # `nixu run nixpkgs#x`: flakes evaluate purely, so allowing unfree needs the
        # env var plus --impure, which must come after the subcommand
        nixu() { NIXPKGS_ALLOW_UNFREE=1 nix "$1" --impure "''${@:2}"; }
      '';

      home.shellAliases.cat = "bat --paging=never";
      programs.bat.enable = true;

      # Its zsh integration adds ls, ll, la, lt and lla
      programs.eza = {
        enable = true;
        git = true;
        icons = "auto";
      };

      programs.fd = {
        enable = true;
        hidden = true;
        ignores = [ ".git/" ];
      };

      programs.ripgrep = {
        enable = true;
        arguments = [
          "--glob=!.git/"
          "--hidden"
          "--smart-case"
        ];
      };

      programs.starship = {
        enable = true;
        settings = lib.importTOML ../config/starship/plain-text-symbols.toml;
      };

      home.packages = [ pkgs.zsh-completions ];
    };

  # /etc/zshrc would repeat what Home Manager's .zshrc already does
  flake.modules.darwin.shell = {
    programs.zsh = {
      enableBashCompletion = false;
      enableGlobalCompInit = false;
      promptInit = "";
    };
  };
}
