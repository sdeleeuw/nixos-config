{ lib, osConfig, ... }:

{
  # Only on hosts that run Niri; the desktop's Niri config includes this file
  config = lib.mkIf osConfig.programs.niri.enable {
    home.file.".config/niri/user.kdl".source = ./config/niri/user.kdl;
  };
}
