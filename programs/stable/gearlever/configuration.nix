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
    (pkgs.gearlever.override {
      python3Packages = pkgs.python3Packages.overrideScope (
        final: prev: {
          # desktop-entry-lib 3.1 writes StartupWMClass under the TryExec key, which hides
          # apps that set it from Gear Lever's list; fixed upstream in 4.1
          desktop-entry-lib = prev.desktop-entry-lib.overridePythonAttrs (old: {
            postPatch = (old.postPatch or "") + ''
              substituteInPlace desktop_entry_lib/__init__.py \
                --replace-fail 'text += f"TryExec={self.StartupWMClass}\n"' \
                               'text += f"StartupWMClass={self.StartupWMClass}\n"'
            '';
          });
        }
      );
    })
  ];
}
