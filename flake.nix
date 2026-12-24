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
        # Use the nightly channel of T3 Code
        (final: prev: { t3code = prev.t3code.override { channel = "nightly"; }; })
        # Captains custom frontend for T3 Code (macOS only, used by darwin/modules/ai-tools.nix)
        (final: _prev: { t3code-captains = final.callPackage ./darwin/packages/t3code-captains.nix { }; })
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