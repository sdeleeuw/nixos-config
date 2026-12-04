{ pkgs, ... }:

{
  # `binfmt` makes AppImages run directly, through appimage-run's FHS sandbox;
  # `enable` alone only installs the command
  programs.appimage = {
    enable = true;
    binfmt = true;

    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [
        # amixer, for AppImages that mute audio while recording
        pkgs.alsa-utils

        # libnghttp2, for AppImages that bundle libsoup without it
        pkgs.nghttp2.lib
      ];
    };
  };

  environment.systemPackages = [
    pkgs.gearlever
  ];
}
