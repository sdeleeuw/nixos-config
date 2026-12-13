{ lib, pkgs, ... }:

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
      ../../programs/unstable/proton-pass/configuration.nix
      ../../programs/unstable/proton-vpn/configuration.nix
      ../../programs/unstable/signal-desktop/configuration.nix
      ../../programs/unstable/slack/configuration.nix
      ../../programs/unstable/spotify/configuration.nix
      ../../programs/unstable/tailscale/configuration.nix
      ../../programs/games/dolphin-emu/configuration.nix
      ../../programs/games/dosbox-staging/configuration.nix
      ../../programs/games/luanti/configuration.nix
      ../../programs/games/ppsspp/configuration.nix
      ../../programs/games/retroarch/configuration.nix
      ../../programs/games/supertuxkart/configuration.nix
      ../../users/sander/configuration.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.luks.devices.crypted.device = "/dev/disk/by-uuid/d40d6d13-b471-4b97-be69-412983f41d8c";

  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";

  networking.hostName = "t480";
  networking.networkmanager.enable = true;

  # Niri settings for this machine's hardware, included by the desktop's Niri config
  environment.etc."niri/host.kdl".source = ./config/niri/host.kdl;

  # Hibernate to the swap LV
  boot.resumeDevice = "/dev/disk/by-uuid/c45eadb1-79eb-4afa-874b-bf0b3a9d41b7";

  # The gauges misreport near empty, so "10% left" can mean seconds: hibernate early
  services.upower = {
    criticalPowerAction = "Hibernate";
    percentageLow = 20;
    percentageCritical = 15;
    percentageAction = 10;
  };

  # Noctalia's recommended services enable power-profiles-daemon; it conflicts with TLP
  services.power-profiles-daemon.enable = lib.mkForce false;

  services.tlp = {
    enable = true;
    settings = {
      # 80% cap slows cell wear; the start threshold stops small top-up cycles
      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80;
      START_CHARGE_THRESH_BAT1 = 75;
      STOP_CHARGE_THRESH_BAT1 = 80;
    };
  };

  # Let the seat user open XREAL glasses' HID interfaces (IMU, MCU) without root;
  # xr-hardware's rules miss newer models. Numbered below 73-seat-late so uaccess applies
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "xreal-udev-rules";
      destination = "/etc/udev/rules.d/70-xreal.rules";
      text = ''
        SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3318", TAG+="uaccess"
      '';
    })
  ];

  programs.git.enable = true;
  programs.vim.enable = true;
  programs.htop.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "26.11";
}
