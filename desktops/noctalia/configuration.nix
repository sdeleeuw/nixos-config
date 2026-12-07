{ config, lib, pkgs, ... }:

{
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  # Niri Wayland compositor
  programs.niri.enable = true;

  # Graphical login via greetd, with Noctalia's greeter
  services.displayManager.noctalia-greeter.enable = true;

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

    # Terminal
    ghostty

    # Wayland clipboard CLI
    wl-clipboard

    # Utilities
    galculator
    mousepad

    # Video player, a GTK frontend for mpv
    celluloid

    # Image viewer
    imv

    # Document viewer, with plugins for PDF (mupdf), PostScript, DjVu and comics
    zathura
  ];

  # Default apps in /etc/xdg/mimeapps.list; a user's own mimeapps.list still wins
  xdg.mime.defaultApplications =
    let
      images = [
        "image/avif"
        "image/bmp"
        "image/gif"
        "image/heif"
        "image/jpeg"
        "image/jxl"
        "image/png"
        "image/svg+xml"
        "image/tiff"
        "image/webp"
      ];
    in
    lib.genAttrs images (_: "imv.desktop")
    // {
      "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";

      # zathura's comic plugin also claims folders; keep them in the file manager
      "inode/directory" = "thunar.desktop";
    };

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

  # Every home-manager user on this host gets the desktop's per-user defaults
  home-manager.sharedModules = [
    ./home.nix
  ];
}
