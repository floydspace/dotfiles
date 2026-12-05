#
#  Shared NixOS configuration for all hosts
#
#  flake.nix
#   └─ ./hosts
#       ├─ default.nix
#       ├─ configuration.nix *
#       └─ ./<host>
#           └─ default.nix
#

{ pkgs, vars, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  programs.zsh.enable = true;

  users.users.${vars.user} = {
    isNormalUser = true;
    description  = "Admin";
    extraGroups  = [ "wheel" ];
    shell = pkgs.zsh;
  };

  home-manager.users.${vars.user} = { pkgs, ... }: {
    programs.zsh.enable = true;
    programs.home-manager.enable = true;

    # The state version is required and should stay at the version you
    # originally installed.
    home.stateVersion = "26.05";
  };
}
