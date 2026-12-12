{ inputs, pkgs, ... }:

let
  unstable = import ../helpers.nix { inherit inputs pkgs; };
in
{
  # There's no daemon or NixOS module: the app sets up its connections through NetworkManager
  environment.systemPackages = [
    unstable.proton-vpn
  ];
}
