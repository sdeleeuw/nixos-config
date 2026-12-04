{ config, lib, pkgs, ... }:

{
  # Started by Hyprland's autostart.lua and Niri's spawn-at-startup, so no systemd service.
  programs.noctalia = {
    enable = true;

    # NetworkManager, bluetooth, UPower and power-profiles-daemon for its integrations.
    recommendedServices.enable = true;
  };

  environment.systemPackages = with pkgs; [
    # Required for Noctalia's GTK3 template
    adw-gtk3
    # seahorse's ssh-askpass lives in libexec; put it on PATH for SSH_ASKPASS in the compositor configs.
    (writeShellScriptBin "seahorse-ssh-askpass" ''
      exec ${seahorse}/libexec/seahorse/ssh-askpass "$@"
    '')
    # Wayland clipboard CLI
    wl-clipboard

    # Utilities
    galculator
    mousepad

    # Video player, a GTK frontend for mpv.
    celluloid
  ];

  programs.hyprland.enable = true;

  # Niri as an alternative compositor while trying it out; pick it in the
  # greeter. Deliberately no xwayland-satellite: the goal is a session
  # without X, so apps that need X simply won't start under niri.
  programs.niri.enable = true;

  programs.thunar.enable = true;

  # Noctalia's gtk templates write theme/color-scheme via dconf; without this
  # those writes are inert and GTK apps stay on Adwaita light.
  programs.dconf.enable = true;

  # Required for the home-manager xfconf module (Thunar settings in home.nix)
  # to apply without a systemd activation error.
  programs.xfconf.enable = true;

  # General-purpose secret-service daemon (libsecret) for storing app secrets.
  services.gnome.gnome-keyring.enable = true;

  # Thunar needs gvfs for trash, removable media, and network mounts.
  services.gvfs.enable = true;

  # Graphical login via greetd, with Noctalia's greeter.
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings.appearance.scheme = "Nord";
  };

  # Sessions aren't linked into /run/current-system/sw, so the greeter only finds them
  # through XDG_DATA_DIRS. The module's own command doesn't set it.
  services.greetd.settings.default_session.command =
    "${lib.getExe' pkgs.coreutils "env"} "
    + "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share "
    + "${lib.getExe' config.services.displayManager.noctalia-greeter.package "noctalia-greeter-session"} --";

  # gnome-keyring only wires PAM auto-unlock for the "login" service by
  # default; greetd needs it set explicitly.
  security.pam.services.greetd.enableGnomeKeyring = true;

  # sander always gets this desktop's home-manager config on any host that
  # imports this module. Other users are unaffected.
  home-manager.users.sander.imports = [
    ./home.nix
  ];
}
