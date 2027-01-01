#
#  Main MacOS system configuration.
#
#  flake.nix
#   └─ ./darwin
#       ├─ default.nix
#       ├─ darwin-configuration.nix *
#       └─ ./modules
#           └─ default.nix
#

{ inputs, pkgs, vars, ... }:

{
  imports = (import ../modules/shell) ++ (import ./modules);

  users.users.${vars.user} = {
    home = "/Users/${vars.user}";
    shell = pkgs.zsh;
  };

  fonts.packages = [
    pkgs.nerd-fonts.monaspace
  ];

  environment = {
    systemPackages = with pkgs; [
      # git # There is some issue with OpenSSL when pushing to github
      # zsh-powerlevel10k # Prompt
    ];
  };

  programs.zsh.enable = true;

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = false;
      cleanup = "zap";
    };
    brews = [
      "git"
    ];
  };

  home-manager.users.${vars.user} = {
    home.stateVersion = "22.05";
  };

  # Set Git commit hash for darwin-version.
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

  # Enable TouchID for sudo authentication
  security.pam.services.sudo_local.touchIdAuth = true;

  # A corporate network can re-sign HTTPS with its own root CA, while other networks use public
  # CAs. Nix trusts one bundle, so build it on every switch from the public CAs plus any company
  # roots kept on this machine as /etc/nix/certs/<name>-root.crt (not in this repo).
  system.activationScripts.extraActivation.text = ''
    mkdir -p /etc/nix/certs
    {
      cat ${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
      for root in /etc/nix/certs/*-root.crt; do
        if [ -f "$root" ]; then echo; cat "$root"; fi
      done
    } > /etc/nix/certs/ca.crt.new
    chmod 644 /etc/nix/certs/ca.crt.new
    mv /etc/nix/certs/ca.crt.new /etc/nix/certs/ca.crt
  '';

  nix = {
    package = pkgs.nix;
    settings = {
      experimental-features = "nix-command flakes";
      ssl-cert-file = "/etc/nix/certs/ca.crt";
      # Public cache of floydspace/nix-packages (pnpm dependencies of t3code-captains)
      extra-substituters = [ "https://floydspace.cachix.org" ];
      extra-trusted-public-keys = [ "floydspace.cachix.org-1:K0+P0JJ1NCatMSNOWIZl/2/liXr3Zo4uts8kzbqgPmo=" ];
    };
    # The daemon reads these instead of the setting above
    envVars = {
      NIX_SSL_CERT_FILE = "/etc/nix/certs/ca.crt";
      NIX_GIT_SSL_CAINFO = "/etc/nix/certs/ca.crt";
    };
    gc = {
      automatic = true;
      interval.Day = 7;
      options = "--delete-older-than 7d";
    };
  };

  system.stateVersion = 5;
}