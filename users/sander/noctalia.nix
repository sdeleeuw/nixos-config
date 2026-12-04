{ config, lib, pkgs, ... }:

{
  # Only on hosts whose desktop turns Noctalia on; home-manager has the option everywhere.
  config = lib.mkIf config.programs.noctalia.enable {
    programs.noctalia.settings = {
      # Sounds are off by default in the stable release.
      audio.enable_sounds = true;

      theme.builtin = "Nord";

      wallpaper.directory = "${config.home.homeDirectory}/.wallpapers";
      wallpaper.default.path = "${config.home.homeDirectory}/.wallpapers/nordic.jpg";

      # Square bar, flush with the screen edges
      bar.default.margin_ends = 0;
      bar.default.radius = 0;

      dock.enabled = true;
      dock.radius = 0;
      dock.icon_size = 40;
      dock.main_axis_padding = 8;
      dock.cross_axis_padding = 4;
      dock.item_spacing = 4;
      dock.pinned = [
        "com.mitchellh.ghostty"
        "thunar"
        "google-chrome"
        "helium"
        "librewolf"
        "codium"
        "dev.zed.Zed"
        "paseo"
        "com.nousresearch.hermes"
        "slack"
        "signal"
        "com.onepassword.OnePassword"
        "mullvad-vpn"
        "vibe_typer"
        "spotify"
        "writer"
        "calc"
        "org.xfce.mousepad"
        "galculator"
        "it.mijorus.gearlever"
      ];
    };

    gtk = {
      enable = true;

      iconTheme = {
        name = "Papirus";
        package = pkgs.papirus-icon-theme;
      };
    };

    # Window rules for this user's own apps, included by the desktop's Niri config
    home.file.".config/niri/user.kdl".source = ./config/niri/user.kdl;

    # Thunar opens in the details view
    xfconf.settings.thunar = {
      "default-view" = "ThunarDetailsView";
      "last-view" = "ThunarDetailsView";
    };
  };
}
