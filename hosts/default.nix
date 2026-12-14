#
#  These are the different profiles that can be used when building on NixOS
#
#  flake.nix
#   └─ ./hosts
#       ├─ default.nix *
#       ├─ configuration.nix
#       └─ ./<host>
#           └─ default.nix
#

{ inputs, overlays, vars, ... }:

let
  # Hosts use unstable by default; pass pkgsInput/hmInput to pin a host to another release
  mkHost =
    { name
    , system
    , pkgsInput ? inputs.nixpkgs
    , hmInput ? inputs.home-manager
    , hostVars ? { }
    , extraModules ? [ ]
    }:
    pkgsInput.lib.nixosSystem {
      inherit system;

      specialArgs = {
        inherit inputs system;
        vars = vars // { hostName = name; } // hostVars;
      };

      modules = [
        { nixpkgs.config.allowUnfree = true; }
        { nixpkgs.overlays = overlays; }
        ./configuration.nix
        hmInput.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
        }
      ] ++ extraModules;
    };
in
{
  mini = mkHost {
    name = "mini";
    system = "x86_64-linux";
    pkgsInput = inputs.nixpkgs-stable;
    hmInput = inputs.home-manager-stable;
    extraModules = [ ./mini ];
  };
}
