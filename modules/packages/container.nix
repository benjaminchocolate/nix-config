{
  flake.modules.darwin.container =
    { config, ... }:
    let
      user = config.system.primaryUser;
    in
    {
      homebrew.brews = [ "container" ];

      home-manager.users.${user} =
        { config, ... }:
        {
          home.file."Developer/container".source =
            config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Application Support/com.apple.container";
        };
    };
}
