# NixOS module (not home-manager), imported by each host after its programs/ modules.
# The greeter runs before anyone logs in, so its colors are set system-wide.
{ config, lib, ... }:

{
  # Only on hosts whose desktop turns Noctalia's greeter on.
  config = lib.mkIf config.services.displayManager.noctalia-greeter.enable {
    services.displayManager.noctalia-greeter.settings.appearance.scheme = "Nord";
  };
}
