{ config, lib, pkgs, ... }:

{
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  # Niri Wayland compositor
  programs.niri.enable = true;

  # Graphical login via greetd, with Noctalia's greeter
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings.appearance.scheme = "Nord";
  };

  # Sessions aren't linked into /run/current-system/sw, so the greeter only finds them
  # through XDG_DATA_DIRS. The module's own command doesn't set it
  services.greetd.settings.default_session.command =
    "${lib.getExe' pkgs.coreutils "env"} "
    + "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share "
    + "${lib.getExe' config.services.displayManager.noctalia-greeter.package "noctalia-greeter-session"} --";

  # gnome-keyring only wires PAM auto-unlock for the "login" service by
  # default; greetd needs it set explicitly
  security.pam.services.greetd.enableGnomeKeyring = true;

  environment.systemPackages = with pkgs; [
    # Required for Noctalia's GTK3 template
    adw-gtk3

    # Wayland clipboard CLI
    wl-clipboard

    # Utilities
    galculator
    mousepad

    # Video player, a GTK frontend for mpv
    celluloid
  ];

  # Thunar file manager
  programs.thunar.enable = true;
  services.gvfs.enable = true;

  # Real-time scheduling for PipeWire, so audio doesn't crackle under load
  security.rtkit.enable = true;

  # Graphical passphrase prompt for ssh, preferred over the terminal even when one is attached
  programs.ssh = {
    enableAskPassword = true;
    askPassword = "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";
  };
  environment.sessionVariables.SSH_ASKPASS_REQUIRE = "prefer";

  # sander always gets this desktop's home-manager config on any host that
  # imports this module. Other users are unaffected
  home-manager.users.sander.imports = [
    ./home.nix
  ];
}
