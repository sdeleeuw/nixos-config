{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.audacity
  ];

  # Make Audacity 4 use Wayland instead of its default xcb backend
  environment.sessionVariables.AU_QT_QPA_PLATFORM = "wayland";
}
