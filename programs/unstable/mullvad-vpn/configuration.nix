{ inputs, pkgs, ... }:

let
  unstable = import ../helpers.nix { inherit inputs pkgs; };
in
{
  services.mullvad-vpn = {
    enable = true;

    # `mullvad` is the daemon and CLI, `mullvad-vpn` only the GUI.
    package = unstable.mullvad;
    gui = {
      enable = true;
      package = unstable.mullvad-vpn;
    };
  };
}
