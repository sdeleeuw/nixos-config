{ config, lib, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ../../desktops/noctalia/configuration.nix
      ../../programs/system/build-essential/configuration.nix
      ../../programs/system/docker/configuration.nix
      ../../programs/system/nix-ld/configuration.nix
      ../../programs/stable/audacity/configuration.nix
      ../../programs/stable/gearlever/configuration.nix
      ../../programs/stable/google-chrome/configuration.nix
      ../../programs/stable/libreoffice/configuration.nix
      ../../programs/stable/librewolf/configuration.nix
      ../../programs/stable/mpv/configuration.nix
      ../../programs/stable/virt-manager/configuration.nix
      ../../programs/unstable/1password/configuration.nix
      ../../programs/unstable/mullvad-vpn/configuration.nix
      ../../programs/unstable/signal-desktop/configuration.nix
      ../../programs/unstable/slack/configuration.nix
      ../../programs/unstable/spotify/configuration.nix
      ../../programs/unstable/tailscale/configuration.nix
      ../../users/sander/1password.nix
      ../../users/sander/noctalia-greeter.nix
      ../../users/sander/vibe-typer.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.luks.devices.crypted.device = "/dev/disk/by-uuid/838dee72-0e92-40bc-a08a-e59055930dd2";

  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";

  networking.hostName = "infinity";
  networking.networkmanager.enable = true;

  users.users = {
    sander = {
      isNormalUser = true;
      home = "/home/sander";
      description = "Sander";
      extraGroups = [
        "docker"
        "libvirtd"
        "networkmanager"
        "wheel"
      ];
    };
  };

  # Niri settings for this machine's hardware, included by the desktop's Niri config
  environment.etc."niri/host.kdl".source = ./config/niri/host.kdl;

  # TUXEDO's drivers for Fn keys, keyboard backlight and the embedded controller
  hardware.tuxedo-drivers = {
    enable = true;

    # Stop charging at 80% to slow cell wear; only applies if the EC supports it
    settings.charging-profile = "stationary";
  };

  # Hibernate to the swap LV, also used by UPower's default critical action (HybridSleep)
  boot.resumeDevice = "/dev/disk/by-uuid/cb3dc79e-5253-4644-8665-3c73f52d29ae";

  programs.git.enable = true;
  programs.vim.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "26.11";
}
