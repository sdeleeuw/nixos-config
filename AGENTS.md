# AGENTS.md

This file provides guidance to AI coding agents (Claude Code, OpenCode, etc.) when working with code in this repository.

## Overview

Personal NixOS flake configuration for two laptops, using home-manager as a flake module. There is one user, `sander`.

- `infinity`: runs GNOME (`desktops/gnome/`).
- `t480`: a ThinkPad T480 that runs the Noctalia desktop on the Niri compositor, plus the `programs/games/` modules and TLP.

Each host imports its own list of `programs/system/`, `programs/stable/`, `programs/unstable/` and `programs/games/` modules, in that order and alphabetically within each group. When adding a program, ask which host(s) it's for, or add it to every host's imports if it's meant to be general. Don't assume `infinity` is the only host.

## Commands

- Check the flake evaluates and all modules parse: `nix flake check`
- Build the system closure without activating it: `nix build .#nixosConfigurations.<host>.config.system.build.toplevel`
- Parse a single module for syntax errors: `nix-instantiate --parse <path/to/file.nix>`
- Evaluate an option to inspect its resolved value: `nix eval .#nixosConfigurations.<host>.config.<option.path>`
- Update flake inputs: `nix flake update` (or `nix flake lock --update-input <name>` for one input)

`<host>` is `infinity` or `t480`. Run `hostname` to see which machine you're on.

Do not run `nixos-rebuild switch` — that activates the config on the live system and is left to the user to run manually.

## Architecture

`flake.nix` is the single entry point. It declares inputs (nixpkgs, nixpkgs-unstable, home-manager) and wires `nixosConfigurations.infinity` and `nixosConfigurations.t480` from `hosts/<name>/configuration.nix`. Each host also gets the home-manager module; the user's own `users/<name>/configuration.nix` (imported by the hosts) points `home-manager.users.<name>` at its `home.nix`.

Modules are split by concern and composed via imports:

- `hosts/<name>/configuration.nix` — the system-level entry point for a host (boot, users, hardware, timezone), importing whichever `desktops/` and `programs/` modules that host needs. Setup that depends on that machine's hardware (e.g. TLP's battery thresholds on `t480`) goes in the host's own `configuration.nix`, not in `programs/`; config files it links live under `hosts/<name>/config/<app>/`.
- `desktops/<name>/` — a desktop environment: `configuration.nix` (system-level: session packages, `programs.niri`, greetd, etc.) and, where the desktop ships user-independent defaults, a paired `home.nix` (home-manager: per-user settings for that desktop). The system module ends with `home-manager.sharedModules = [ ./home.nix ]`, tying the two halves together so importing the desktop's system module automatically gives every home-manager user the matching home-manager config. This keeps system and home-manager config from drifting out of sync. `desktops/gnome/` is the exception: it is system-only, and all of its per-user settings live in `users/sander/gnome.nix` so other users get plain GNOME. Config for a program that's tightly coupled to the desktop itself (e.g. Niri, Ghostty, Thunar) lives inline in the desktop's own files rather than as a separate `programs/` module — see `desktops/noctalia/home.nix`. App config files live under `desktops/<name>/config/<app>/` and are linked individually with `home.file.".config/<app>"` (never mount all of `~/.config` at once — other modules also write there).
- `programs/<group>/<name>/` — a single program/tool, as `configuration.nix` (system-level) and/or `home.nix` (home-manager), depending on what the program needs. The group says what kind of program it is and where its package comes from:
  - `system/`: system utilities from stable, not opened as an app: toolchains, runtimes, daemons and system layers (e.g. `build-essential`, `docker`, `nix-ld`, `uv`).
  - `stable/`: user-facing GUI applications from stable (e.g. `librewolf`, `virt-manager`, `vlc`).
  - `unstable/`: any module that takes a package from `nixpkgs-unstable` (see "Unstable packages"), GUI app or utility alike (e.g. `vscodium`, `github-cli`, `tailscale`). Where the package comes from wins over what kind of program it is.
  - `games/`: games and emulators. Currently only `t480` imports them.
  When a program moves between groups, move its directory and update the import paths. Hosts import them one by one, so a program meant for every machine (e.g. `programs/unstable/1password`, `programs/system/docker`) has to be added to each host's imports.
- `users/<name>/configuration.nix` — the user's NixOS module, imported by each host after its `programs/` modules: the account and its groups, user-specific system setup (e.g. polkit and uinput for apps installed outside Nix, the greeter's colors), and `home-manager.users.<name>.imports = [ ./home.nix ]`. Config files the user's modules link or seed live under `users/<name>/config/`.
- `users/<name>/home.nix` — the base home-manager config for a user, imported by the user's `configuration.nix`. Put things here that should apply regardless of which desktop/host is in use (e.g. `programs.git`, `programs/system/uv`, GTK bookmarks), including tools that are just this user's preference rather than something the system needs (e.g. `ffmpeg`, `flac` and `lame` in `home.packages`). Desktop-specific home-manager config that every user should get belongs in the relevant `desktops/*/home.nix` instead. When a user preference must override a desktop default *only if that desktop is present* (e.g. Noctalia dock pins), use a gated override module such as `users/<name>/noctalia.nix` (`lib.mkIf config.programs.noctalia.enable { ... }`; home-manager declares the option on every host, so check that it's enabled, not that it exists) rather than putting user apps into the desktop module. For a desktop without a `home.nix` (GNOME), gate the whole user module on the system option instead: `lib.mkIf osConfig.services.desktopManager.gnome.enable` in `users/<name>/gnome.nix`. It must be an `mkIf`, since `lib.optionalAttrs config...` recurses while the home-manager submodule type is resolved.

### Conventions

- **Unstable packages**: the base system tracks `nixpkgs` (`nixos-26.11`); individual apps may instead take a single package from `nixpkgs-unstable`. Do that only when (a) stable lags far behind upstream (e.g. Zed, VSCodium), or (b) the app is a client for an external online service whose server side sets the pace (e.g. 1Password, GitHub CLI, Mullvad, Signal, Slack, Spotify, Tailscale). Everything else stays on stable. Take only the package from unstable, not its NixOS module: a module from unstable can use options this release doesn't have. Put such a module under `programs/unstable/`, import `programs/unstable/helpers.nix` (as `../helpers.nix`) and point the module's `package` option at it (e.g. `programs.vscodium.package = unstable.vscodium`). Do **not** add a `nixpkgs.overlays` entry for this. `programs/unstable/helpers.nix` builds the `nixpkgs-unstable` package set and reuses `pkgs.config`, so a module's local `allowUnfreePackages` declaration still applies to the unstable package. Only fall back to an overlay when a package is pulled in indirectly and has no `package` option to override.
- **Unfree packages**: never set `nixpkgs.config.allowUnfree = true` or override `allowUnfreePredicate` globally. Each module that needs an unfree package declares it locally with `nixpkgs.config.allowUnfreePackages = [ "pkg-name" ]`, which merges additively across modules (see `programs/unstable/1password/configuration.nix`).
- **Secrets**: never committed to the repo or referenced as Nix store paths (which would copy them into the world-readable store). Reference a plain runtime path instead (e.g. `"${config.home.homeDirectory}/.config/<app>/env"` passed to a module's `environmentFiles`) and document that the user must create the file themselves.
- **Mutable user files**: don't manage user-editable files with `home.file` (that makes a read-only store symlink). Seed defaults once via `home.activation` when the target is missing — see the GTK bookmarks seed in `users/sander/home.nix`. Where an app also reads a system-wide default (e.g. mutter's `/etc/xdg/monitors.xml`), prefer linking that from the host instead.
- **Comments**: keep code comments compact: preferably 1–2 lines, at most 3. Say what a line does or why it's there; put a short comment directly above a non-obvious line rather than one long block at the top of the file. Put a blank line above each comment (block), except at the start of the file or directly after an opening `{`, `[` or `(`. Keep a comment about the code it sits next to: don't name a user, their config, or which other apps happen to be installed, since that goes stale when those change.
- **Lists**: always put list elements on their own lines, even for a single element (`[`, one element per line, `];`), so adding one is a one-line diff. Generated files (`hardware-configuration.nix`) are left as generated.
- **Commit messages**: focus on *why*, not *what* — the diff already shows what changed. Look at `git log` for tone/length before writing one.

### Noctalia gotchas

- **Built-in modules**: Noctalia and its greeter come from stable `nixpkgs` (binary-cached) and use the NixOS modules `programs.noctalia` and `services.displayManager.noctalia-greeter`, plus home-manager's `programs.noctalia` for settings. Noctalia is started by Niri's `spawn-at-startup`, so the modules' systemd service stays off. The greeter module's own greetd command doesn't set `XDG_DATA_DIRS`, so `desktops/noctalia/configuration.nix` overrides it to include the session files.
- **Downgrades**: Noctalia refuses a `settings.toml` whose `config_version` is newer than it supports (`version N is newer than supported version M`). When moving to an older release, lower that value in `~/.local/state/noctalia/settings.toml`.
- **Config vs runtime state**: `programs.noctalia.settings` (Nix) only seeds *defaults* into `~/.config/noctalia/config.toml`. The app's own mutable state at `~/.local/state/noctalia/settings.toml` (written when the user changes things through the settings UI) can shadow those defaults once it exists — so a rebuild doesn't always change what's visibly active until the runtime state is also updated (via the UI, or by clearing it).
- **Dock pins**: the desktop sets a minimal `settings.dock.pinned` with `lib.mkDefault` (apps that ship with the desktop). User-specific pins live in `users/<name>/noctalia.nix` and replace that list when Noctalia is loaded. Nested TOML lists don't merge additively — keep the full pin list in one place (the override), not split across modules without `mkDefault`/`mkForce`.
- **Discovering valid ids**: dock pins, theme template ids, and greeter color schemes aren't documented in this repo. Find them by inspecting the installed packages directly: theme template ids are the keys under `[templates.*]` in `share/noctalia/assets/templates/builtin.toml` inside the `noctalia` package in the Nix store; dock pin ids match `.desktop` file basenames under `/run/current-system/sw/share/applications`; builtin color scheme names can be found via the `noctalia` package's shell completions (e.g. `share/bash-completion/completions/noctalia`).
- **Niri theming**: Noctalia's niri template writes `~/.config/niri/noctalia.kdl` and appends `include "noctalia.kdl"` to `config.kdl`, which is a read-only store symlink. The include therefore lives literally at the end of `desktops/noctalia/config/niri/config.kdl` as `include optional=true "noctalia.kdl"`. The `optional=true` matters: a plain include makes niri reject the whole config until Noctalia has run once. Only `config.kdl` is linked (not the whole `~/.config/niri` directory), so Noctalia can still write `noctalia.kdl` next to it.
- **Stock Niri config**: `desktops/noctalia/config/niri/config.kdl.dist` is Niri's stock `resources/default-config.kdl` for the installed version and isn't linked anywhere. Diff it against `config.kdl` (`git diff --no-index`) to see what we changed, and refresh it from the new Niri source when Niri is upgraded. Our changes follow Noctalia's recommendations at https://docs.noctalia.dev/noctalia/compositor-settings/niri/.
- **Niri includes**: the desktop's `config.kdl` holds no machine or user settings. It includes `/etc/niri/host.kdl` (`hosts/<name>/config/niri/host.kdl`, linked by the host's `configuration.nix`, e.g. output scale) and `~/.config/niri/user.kdl` (`users/<name>/config/niri/user.kdl`, linked by `users/<name>/noctalia.nix`, e.g. window rules for the user's own apps), both `optional=true` and before `noctalia.kdl`. Niri merges `output` sections by name and inserts included window rules at the `include` line.
- **Niri without X**: the Niri session deliberately has no `xwayland-satellite`; apps that need X won't start under Niri. Prefer native Wayland flags over adding it back.

### Hardware note

Both hosts are laptops whose built-in panel is `eDP-1`, not desktops with a fixed external monitor. Don't hardcode external output names (e.g. `DP-1`) into Niri output or workspace config (which belongs in `hosts/<name>/config/niri/host.kdl`) unless the rule is meant to apply only while docked — it silently breaks (or leaves things in an unexpected state, e.g. wrong starting workspace) when undocked.
