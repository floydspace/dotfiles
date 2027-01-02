#
#  flake.nix *
#   ├─ ./darwin/default.nix
#   ├─ ./hosts/default.nix
#   └─ ./nix/default.nix (disabled; standalone Home Manager)
#

{
  description = "Floydspace Nix and Nix Darwin System Flake Configuration";

  inputs =
    {
      nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # Nix Packages (Default)

      nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05"; # Nix Packages for the NixOS mini

      # Personal package collection (OpenCode, T3 Code), applied as an overlay
      nix-packages = {
        url = "github:floydspace/nix-packages";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # User Environment Manager
      home-manager = {
        url = "github:nix-community/home-manager";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      home-manager-stable = {
        url = "github:nix-community/home-manager/release-26.05";
        inputs.nixpkgs.follows = "nixpkgs-stable";
      };

      # MacOS Package Management
      darwin = {
        url = "github:lnl7/nix-darwin/master";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };

  outputs = inputs @ { self, ... }: # Function telling flake which inputs to use
    let
      overlays = [
        inputs.nix-packages.overlays.default
        # Use the nightly channel of T3 Code; the Captains frontend is pinned to the same version
        (final: prev: {
          t3code = prev.t3code.override { channel = "nightly"; };
          t3code-captains = prev.t3code-captains.override { t3code = final.t3code; };
        })
        # The Mini already uses nixpkgs-stable, so this is a no-op there; on Darwin it avoids
        # unstable's gitstatus dependency build failure until nixpkgs fixes #608442.
        (final: _prev: {
          gitstatus = inputs.nixpkgs-stable.legacyPackages.${final.stdenv.hostPlatform.system}.gitstatus;
        })
        # Use the same unstable Copilot CLI version on all hosts, including the stable mini.
        (final: _prev: {
          github-copilot-cli = (import inputs.nixpkgs {
            system = final.stdenv.hostPlatform.system;
            config.allowUnfree = true;
          }).github-copilot-cli;
        })
        # T3 Code requires Codex >= 0.159.0, while nixpkgs stable ships 0.146.0.
        (final: _prev: {
          codex = (import inputs.nixpkgs {
            system = final.stdenv.hostPlatform.system;
            config.allowUnfree = true;
          }).codex;
        })
      ];

      vars = {
        user = "admin";
      };
    in
    {
      darwinConfigurations = (
        import ./darwin {
          inherit inputs overlays vars;
        }
      );

      nixosConfigurations = (
        import ./hosts {
          inherit inputs overlays vars;
        }
      );

    # Disabled: standalone home-manager is only for machines without NixOS/nix-darwin.
    # Here home-manager runs as a module of each host, so ./nix does not exist.
    #   homeConfigurations = (
    #     import ./nix {
    #       inherit (nixpkgs) lib;
    #       inherit inputs nixpkgs home-manager;
    #     }
    #   );
    };
}