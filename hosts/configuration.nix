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
  imports = import ../modules/shell;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  programs.zsh.enable = true;

  users.users.${vars.user} = {
    isNormalUser = true;
    description  = "Admin";
    extraGroups  = [ "wheel" ];
    shell = pkgs.zsh;
  };

  home-manager.users.${vars.user} = {
    programs.zsh.enable = true;
    programs.home-manager.enable = true;

    # The t3 package is installed system-wide; Home Manager merges these into
    # ~/.t3/userdata/settings.json without replacing app-managed settings.
    programs.t3code = {
      enable = true;
      package = null;
      userSettings = {
        addProjectBaseDirectory = "~/Projects";
        ghqCloneLayout = true;
        providerInstances = {
          opencode = {
            driver = "opencode";
            enabled = true;
            usageAccess = "allowed";
          };
        };
      };
    };

    # The state version is required and should stay at the version you
    # originally installed.
    home.stateVersion = "26.05";
  };
}
