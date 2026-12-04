{
  config,
  lib,
  pkgs,
  ...
}:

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
      ./niri.nix
      ./noctalia.nix
      ./oudommen.nix
    ];

  home.username = "sander";
  home.homeDirectory = "/home/sander";

  home.file.".wallpapers" = {
    source = ../../wallpapers;
    recursive = true;
  };

  # Creates ~/Downloads, ~/Documents, ~/Pictures, ~/Music, ~/Videos and
  # ~/Projects (home-manager's default set, which conveniently already
  # includes Projects) so the gtk bookmarks below resolve to real
  # directories instead of dangling shortcuts.
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  # Seed mutable bookmarks once; edit freely afterwards without HM clobbering.
  home.activation.seedGtkBookmarks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    bookmarks="$HOME/.config/gtk-3.0/bookmarks"
    if [[ ! -e $bookmarks ]]; then
      mkdir -p "$(dirname "$bookmarks")"
      install -m 644 ${./gtk-3.0/bookmarks} "$bookmarks"
    fi
  '';

  programs.git = {
    enable = true;
    settings.user = {
      name = "Sander de Leeuw";
      email = "s.deleeuw@gmail.com";
    };
  };

  home.packages = [
    # Command-line audio encoders for converting to FLAC and MP3.
    pkgs.flac
    pkgs.lame

    # ffmpeg and ffprobe, for converting and inspecting audio and video.
    pkgs.ffmpeg

    # A python3 on PATH for quick scripts, independent of uv/poetry projects.
    pkgs.python3
  ];

  # For tools installed outside Nix by their own installers.
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  # PortAudio (a nix-ld library) is needed by Hermes' prebuilt Python for
  # microphone capture -- wake word and voice mode. nix-ld makes it loadable,
  # but sounddevice locates it with ctypes.util.find_library(), which searches
  # ld.so.cache alone -- absent on NixOS -- so it reports "not found". Putting
  # the lib dir on LD_LIBRARY_PATH fixes the lookup as well as the dlopen.
  # environment.d (not home.sessionVariables) so GUI apps launched by the
  # desktop get it too, not just login shells.
  systemd.user.sessionVariables.LD_LIBRARY_PATH = "${pkgs.portaudio}/lib";

  programs.vim.enable = true;

  programs.bash = {
    enable = true;
    shellAliases.dc = "docker compose";
  };

  # Fixed-path SSH agent (socket at $XDG_RUNTIME_DIR/ssh-agent) instead of a
  # password manager's agent. IdentityAgent overrides SSH_AUTH_SOCK for ssh
  # and git, so this works even without SSH_AUTH_SOCK exported in the shell.
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    # The upstream default config is deprecated; pin the values we want
    # explicitly instead (same defaults as before, plus IdentityAgent).
    enableDefaultConfig = false;
    settings."*" = {
      IdentityAgent = "\${XDG_RUNTIME_DIR}/ssh-agent";
      ForwardAgent = false;
      AddKeysToAgent = "yes";
      Compression = false;
      ServerAliveInterval = 0;
      ServerAliveCountMax = 3;
      HashKnownHosts = false;
      UserKnownHostsFile = "~/.ssh/known_hosts";
      ControlMaster = "no";
      ControlPath = "~/.ssh/master-%r@%n:%p";
      ControlPersist = "no";
    };
  };

  # `programs.ssh` links `~/.ssh/config` to a read-only file in the Nix
  # store. OpenSSH rejects that target ("Bad owner or permissions") because
  # the store file isn't owned by the user, which breaks git pushes from
  # agents. Force the generated symlink to be replaceable, then overwrite it
  # with a real user-owned copy after each activation.
  home.file.".ssh/config".force = true;

  home.activation.sshConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    mkdir -p -m 700 "$HOME/.ssh"
    rm -f "$HOME/.ssh/config"
    install -m 600 ${config.home.file.".ssh/config".source} "$HOME/.ssh/config"
  '';

  home.stateVersion = "26.05";
}
