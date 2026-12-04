# NixOS module for this user, imported by each host after its programs/ modules;
# it pulls in the user's home-manager config (home.nix) as well
{ config, lib, pkgs, ... }:

{
  users.users.sander = {
    isNormalUser = true;
    description = "Sander";
    extraGroups = [
      "docker"
      "libvirtd"
      "networkmanager"
      "wheel"

      # Input devices and /dev/uinput, so Vibe Typer can type into other apps
      "input"
      "uinput"
    ];
  };

  # Lets Vibe Typer (an AppImage) create a virtual keyboard; it pastes through wl-clipboard
  hardware.uinput.enable = true;
  environment.systemPackages = [
    pkgs.wl-clipboard
  ];

  # The polkit policy allows no one by default, so without this 1Password can't unlock with
  # system authentication (account password or fingerprint), which its `op` CLI integration needs
  programs._1password-gui.polkitPolicyOwners = [
    "sander"
  ];

  # Nord colors for Noctalia's greeter, on hosts that use it; it runs before login, so system-wide
  services.displayManager.noctalia-greeter.settings.appearance.scheme =
    lib.mkIf config.services.displayManager.noctalia-greeter.enable "Nord";

  # Hermes' prebuilt Python records audio through PortAudio: nix-ld makes it loadable, and
  # LD_LIBRARY_PATH lets sounddevice's find_library() (which only checks ld.so.cache) find it
  programs.nix-ld.libraries = [
    pkgs.portaudio
  ];
  home-manager.users.sander.systemd.user.sessionVariables.LD_LIBRARY_PATH = "${pkgs.portaudio}/lib";

  home-manager.users.sander.imports = [
    ./home.nix
  ];
}
