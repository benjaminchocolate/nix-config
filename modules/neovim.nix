{
  flake.modules.homeManager.neovim = {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      withPython3 = false;
      withRuby = false;
      initLua = "vim.o.termguicolors = false"; # use the terminal's colors, not Neovim's own theme
    };

    home.sessionVariables = {
      # Editing secrets: no swap file, no saved history or registers
      SOPS_EDITOR = "nvim -n -i NONE";
      # The age key lives in the Keychain, not in a file any process can read
      SOPS_AGE_KEY_CMD = "security find-generic-password -l 'SOPS Age Key' -w";
    };
  };

  flake.modules.nixos.neovim = {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
  };
}
