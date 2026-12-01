{
  flake.modules.homeManager.links =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.file = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        "Developer/container".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Application Support/com.apple.container";
      };
    };
}
