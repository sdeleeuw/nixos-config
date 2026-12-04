{ config, lib, ... }:

{
  # Only on hosts whose desktop turns Noctalia on; home-manager has the option everywhere.
  config = lib.mkIf config.programs.noctalia.enable {
    programs.noctalia.settings = {
      wallpaper.directory = "${config.home.homeDirectory}/.wallpapers";
      wallpaper.default.path = "${config.home.homeDirectory}/.wallpapers/nordic.jpg";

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
  };
}
