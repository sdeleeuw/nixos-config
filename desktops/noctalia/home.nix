{ lib, pkgs, ... }:

{
  # Noctalia configs
  programs.noctalia = {
    enable = true;

    # Apps that follow Noctalia's colors
    settings.theme.templates.builtin_ids = [
      "gtk3"
      "gtk4"
      "qt"
      "ghostty"
      "niri"
    ];

    # The desktop's own apps, for when the dock is enabled
    settings.dock.pinned = lib.mkDefault [
      "thunar"
      "com.mitchellh.ghostty"
      "org.xfce.mousepad"
      "galculator"
    ];
  };

  # Niri configs. Linked as a single file, not the whole directory, because
  # Noctalia's niri theme template writes noctalia.kdl next to it
  home.file.".config/niri/config.kdl".source = ./config/niri/config.kdl;

  # Ghostty, the desktop's terminal
  programs.ghostty = {
    enable = true;

    # Noctalia's Ghostty template appends this line to the config, a read-only
    # store symlink; setting it here makes the template skip the write
    settings.theme = "noctalia";

    # Installed system-wide by the desktop; this only writes the config
    package = null;

    # The system-wide package already provides the systemd user service
    systemd.enable = false;
  };

  # Pointer cursor
  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    size = 24;
    package = pkgs.adwaita-icon-theme;
    x11.enable = true;
    gtk.enable = true;
  };
}
