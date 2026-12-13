{ pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ../../desktops/gnome/configuration.nix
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
      ../../users/sander/configuration.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.luks.devices.crypted.device = "/dev/disk/by-uuid/838dee72-0e92-40bc-a08a-e59055930dd2";

  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";

  networking.hostName = "infinity";
  networking.networkmanager.enable = true;

  # TUXEDO's drivers for Fn keys, keyboard backlight and the embedded controller
  hardware.tuxedo-drivers = {
    enable = true;

    # Stop charging at 80% to slow cell wear; only applies if the EC supports it
    settings.charging-profile = "stationary";
  };

  # Hibernate to the swap LV, also used by UPower's default critical action (HybridSleep)
  boot.resumeDevice = "/dev/disk/by-uuid/cb3dc79e-5253-4644-8665-3c73f52d29ae";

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
