{ config, lib, pkgs, ... }:

{
  imports =
    [
      ../../programs/system/fnm/home.nix
      ../../programs/system/poetry/home.nix
      ../../programs/system/uv/home.nix
      ../../programs/unstable/github-cli/home.nix
      ../../programs/unstable/vscodium/home.nix
      ../../programs/unstable/zed-editor/home.nix
      ./gnome.nix
      ./noctalia.nix
    ];

  home.file.".wallpapers" = {
    source = ../../wallpapers;
    recursive = true;
  };

  # Create the standard folders (Downloads, Documents, …, Projects), so the
  # bookmarks below point to real directories
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  # Seed mutable bookmarks once; edit freely afterwards without HM clobbering
  home.activation.seedGtkBookmarks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    bookmarks="$HOME/.config/gtk-3.0/bookmarks"
    if [[ ! -e $bookmarks ]]; then
      mkdir -p "$(dirname "$bookmarks")"
      install -m 644 ${./config/gtk-3.0/bookmarks} "$bookmarks"
    fi
  '';

  # Papirus icons for GTK apps, on every desktop
  gtk = {
    enable = true;

    iconTheme = {
      name = "Papirus";
      package = pkgs.papirus-icon-theme;
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Sander de Leeuw";
      email = "s.deleeuw@gmail.com";
    };
  };

  home.packages = [
    # Command-line audio encoders for converting to FLAC and MP3
    pkgs.flac
    pkgs.lame

    # ffmpeg and ffprobe, for converting and inspecting audio and video
    pkgs.ffmpeg

    # A python3 on PATH for quick scripts, independent of uv/poetry projects
    pkgs.python3
  ];

  # For tools installed outside Nix by their own installers
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  programs.bash = {
    enable = true;
    shellAliases.dc = "docker compose";
  };

  # Loads a project's Nix dev shell from its .envrc on cd; nix-direnv caches it
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Initial Ghostty window size in cells; only written where a desktop enables Ghostty
  programs.ghostty.settings = {
    window-width = 120;
    window-height = 40;
  };

  # Fixed-path SSH agent (socket at $XDG_RUNTIME_DIR/ssh-agent) instead of a
  # password manager's agent; IdentityAgent below points ssh and git at it
  services.ssh-agent.enable = true;

  # Only our own choices; everything else stays at OpenSSH's defaults
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      IdentityAgent = "\${XDG_RUNTIME_DIR}/ssh-agent";
      AddKeysToAgent = "yes";
    };
  };

  # OpenSSH rejects a config that isn't owned by the user ("Bad owner or permissions"),
  # e.g. a store symlink inside a sandbox, so replace the link with a user-owned copy
  home.file.".ssh/config".force = true;

  home.activation.sshConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    mkdir -p -m 700 "$HOME/.ssh"
    rm -f "$HOME/.ssh/config"
    install -m 600 ${config.home.file.".ssh/config".source} "$HOME/.ssh/config"
  '';

  home.stateVersion = "26.11";
}
