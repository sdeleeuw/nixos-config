{ pkgs, ... }:

{
  home.packages = [
    pkgs.fnm
  ];

  # No home-manager module for fnm; --use-on-cd switches Node versions per
  # directory (.node-version, .nvmrc)
  programs.bash.initExtra = ''
    eval "$(${pkgs.fnm}/bin/fnm env --use-on-cd --shell bash)"
  '';
}
