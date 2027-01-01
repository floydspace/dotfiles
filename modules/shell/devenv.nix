#
#  Shared devenv shell configuration for all hosts.
#
#  flake.nix
#   ├─ ./darwin/default.nix
#   ├─ ./hosts/default.nix
#   └─ ./modules/shell
#       ├─ default.nix
#       └─ devenv.nix *
#

{ pkgs, vars, ... }:

{
  home-manager.users.${vars.user} = {
    home.packages = [ pkgs.devenv ];

    programs.zsh.initContent = ''
      eval "$(${pkgs.devenv}/bin/devenv hook zsh -- --no-reload)"
    '';
  };
}
