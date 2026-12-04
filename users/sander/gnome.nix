{ lib, osConfig, pkgs, config, ... }:

{
  # Only on hosts that run GNOME; it must be an `mkIf` on `osConfig` (see AGENTS.md)
  config = lib.mkIf osConfig.services.desktopManager.gnome.enable {
    # Shell extensions: tray icons and a taskbar-style panel
    programs.gnome-shell = {
      enable = true;

      extensions = [
        { package = pkgs.gnomeExtensions.appindicator; }
        { package = pkgs.gnomeExtensions.dash-to-panel; }
      ];
    };

    # Desktop look, written to dconf (manual changes win until the next switch)
    dconf.settings = {
      # Icons and cursor are set through home-manager's gtk and pointerCursor
      "org/gnome/desktop/interface".color-scheme = "prefer-dark";

      # Same wallpaper for light and dark mode
      "org/gnome/desktop/background" = {
        picture-uri = "file://${config.home.homeDirectory}/.wallpapers/nordic.jpg";
        picture-uri-dark = "file://${config.home.homeDirectory}/.wallpapers/nordic.jpg";
        picture-options = "zoom";
      };

      # GNOME only shows a close button by default; add minimize and maximize
      "org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";

      # Tighter dash-to-panel icon spacing so all favorites fit on the panel
      "org/gnome/shell/extensions/dash-to-panel" = {
        appicon-margin = 2;
        appicon-padding = 2;
      };

      # Dock favorites
      "org/gnome/shell".favorite-apps = [
        "com.mitchellh.ghostty.desktop"
        "org.gnome.Nautilus.desktop"
        "google-chrome.desktop"
        "helium.desktop"
        "librewolf.desktop"
        "codium.desktop"
        "dev.zed.Zed.desktop"
        "paseo.desktop"
        "com.nousresearch.hermes.desktop"
        "slack.desktop"
        "signal.desktop"
        "com.onepassword.OnePassword.desktop"
        "mullvad-vpn.desktop"
        "vibe_typer.desktop"
        "spotify.desktop"
        "writer.desktop"
        "calc.desktop"
        "org.gnome.TextEditor.desktop"
        "org.gnome.Calculator.desktop"
        "it.mijorus.gearlever.desktop"
      ];
    };

    # Ghostty instead of GNOME Console as the terminal
    programs.ghostty.enable = true;

    # Apply the Adwaita cursor to GTK and X11/XWayland apps too
    home.pointerCursor = {
      enable = true;
      name = "Adwaita";
      size = 24;
      package = pkgs.adwaita-icon-theme;

      gtk.enable = true;
      x11.enable = true;
    };

    # Mutter auto-picks 125% for the t480's panel and only reads the scale from monitors.xml;
    # seed it once so Settings > Displays can still change it (other panels ignore it)
    home.activation.seedMonitorsXml = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      monitors="$HOME/.config/monitors.xml"
      if [[ ! -e $monitors ]]; then
        mkdir -p "$(dirname "$monitors")"
        install -m 644 ${./config/monitors.xml} "$monitors"
      fi
    '';
  };
}
