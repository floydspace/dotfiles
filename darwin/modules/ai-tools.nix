#
#  AI tools for the MacBook M2 Pro
#
#  flake.nix
#   └─ ./darwin
#       ├─ m2pro.nix
#       └─ ./modules
#           └─ ai-tools.nix *
#

{ pkgs, vars, ... }:

{
  home-manager.users.${vars.user}.home.packages = with pkgs; [
    # github-copilot-app # Disabled by corporate admin
    opencode-desktop
    t3code
  ];

  homebrew.casks = [ "copilot-cli" ];
}
