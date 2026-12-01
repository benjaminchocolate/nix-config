{
  flake.modules.darwin.security = {
    security.pam.services.sudo_local.touchIdAuth = true;

    networking.applicationFirewall = {
      enable = true;
      blockAllIncoming = false; # must stay off, or the allowlist is ignored
      allowSigned = false;
      allowSignedApp = false;
      enableStealthMode = true;
    };
  };
}
