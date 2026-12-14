#
#  flake.nix *
#   ├─ ./darwin
#   │   └─ default.nix
#   ├─ ./hosts
#   │   └─ default.nix
#   ├─ ./overlays
#   │   ├─ opencode.nix
#   │   └─ t3code.nix
#   └─ ./nix
#       └─ default.nix
#

{
  description = "Floydspace Nix and Nix Darwin System Flake Configuration";

  inputs =
    {
      nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # Nix Packages (Default)

      nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05"; # Nix Packages for the NixOS mini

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
        (import ./overlays/t3code.nix { inherit inputs; })
        (import ./overlays/opencode.nix { inherit inputs; })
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