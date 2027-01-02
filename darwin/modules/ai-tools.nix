#
#  AI tools
#
#  flake.nix
#   └─ ./darwin
#       ├─ <host>.nix
#       └─ ./modules
#           ├─ default.nix
#           └─ ai-tools.nix *
#

{ pkgs, vars, ... }:

{
  home-manager.users.${vars.user} = {
    imports = [ ./t3code-desktop-settings.nix ];

    home.packages = with pkgs; [
      # github-copilot-app # Disabled by corporate admin
      # codex # Also disallowed by corporate policy
      github-copilot-cli
      opencode
      opencode-desktop
      t3code
      t3code-captains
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
      # Captains custom frontend. T3 Code resolves the saved directory at startup and
      # skips it unless it is the resolved path, so this must be the store path, not
      # a symlink. Remove this and t3code-captains from home.packages to go back to
      # the bundled frontend.
      desktopSettings = {
        customFrontend = {
          directory = "${pkgs.t3code-captains}/share/t3code-captains";
        };
      };
    };

    # t3 launcher written by the T3 Code desktop app
    home.sessionPath = [ "$HOME/.t3/bin" ];
  };

  # launchd.user.envVariables only runs `launchctl setenv` during activation, so the
  # values are lost on reboot. This agent sets them again on every login.
  # - The prebuilt app has no telemetry setting; the env var is read at startup
  # - The app lives in the read-only Nix store, so update it via the nix-packages input
  # - nixpkgs needs no switch because its source build is unpackaged and has no update feed;
  #   the prebuilt signed app here does, so the env var is the only off switch
  # - Known limitation: an app restored at login before this agent runs misses the
  #   variables and keeps its updater on; quit and relaunch T3 Code to fix it
  launchd.user.agents.t3code-env.serviceConfig = {
    ProgramArguments = [
      "/bin/sh"
      "-c"
      "launchctl setenv T3CODE_TELEMETRY_ENABLED false && launchctl setenv T3CODE_DISABLE_AUTO_UPDATE true"
    ];
    RunAtLoad = true;
  };

  # Keep T3 Code in the Dock. The entry points at the store path instead of the Home Manager
  # symlink, which would show an alias arrow. Each switch repoints it to the new version.
  # --replacing swaps an existing entry in place (keeping its position) and adds one at the
  # end if missing. The old Beta entry from the stable channel is removed.
  system.activationScripts.postActivation.text = ''
    echo "pinning T3 Code to the Dock..." >&2
    sudo -u ${vars.user} -H ${pkgs.dockutil}/bin/dockutil \
      --add "${pkgs.t3code}/Applications/T3 Code (Nightly).app" \
      --replacing "T3 Code (Nightly)" || true
    sudo -u ${vars.user} -H ${pkgs.dockutil}/bin/dockutil --remove "T3 Code (Beta)" || true
  '';
}
