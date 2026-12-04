{ pkgs, ... }:

{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Drop the onboarding/documentation apps; keep the rest of the GNOME suite.
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-user-docs
  ];

  # Adwaita-style titlebars for Qt 6 apps; Qt 6 picks it up on GNOME without extra config.
  environment.systemPackages = with pkgs; [
    qadwaitadecorations-qt6
  ];
}
