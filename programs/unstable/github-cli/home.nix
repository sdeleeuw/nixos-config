{ inputs, pkgs, ... }:

let
  unstable = import ../helpers.nix { inherit inputs pkgs; };
in
{
  # programs.gh only exists in home-manager, not NixOS. It also makes gh
  # git's credential helper for github.com, so HTTPS pushes use `gh auth login`
  programs.gh = {
    enable = true;
    package = unstable.gh;

    # Home-manager makes config.yml read-only, so set what `gh auth login` would write there
    settings.git_protocol = "https";
  };
}
