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
  home-manager.users.${vars.user} = {
    home.packages = with pkgs; [
      # github-copilot-app # Disabled by corporate admin
      opencode
      opencode-desktop
      t3code
    ];

    # The t3 package is installed above; Home Manager only manages its settings.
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

    # t3 launcher written by the T3 Code desktop app
    home.sessionPath = [ "$HOME/.t3/bin" ];
  };

  # The prebuilt app has no telemetry setting; the env var is read at startup
  launchd.user.envVariables.T3CODE_TELEMETRY_ENABLED = "false";

  # The app lives in the read-only Nix store, so update it via overlays/t3code.nix
  launchd.user.envVariables.T3CODE_DISABLE_AUTO_UPDATE = "true";

  homebrew.casks = [ "copilot-cli" ];
}
