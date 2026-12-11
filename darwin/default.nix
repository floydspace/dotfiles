#
#  These are the different profiles that can be used when building on MacOS
#
#  flake.nix
#   └─ ./darwin
#       ├─ default.nix *
#       ├─ darwin-configuraiton.nix
#       └─ <host>.nix
#

{ inputs, overlays, vars, ... }:

let
  mkHost =
    { name
    , system
    , hostVars ? { }
    , extraModules ? [ ]
    }:
    inputs.darwin.lib.darwinSystem {
      inherit system;

      specialArgs = {
        inherit inputs system;
        vars = vars // { hostName = name; } // hostVars;
      };

      modules = [
        { nixpkgs.config.allowUnfree = true; }
        { nixpkgs.overlays = overlays; }
        ./darwin-configuration.nix
        inputs.home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
        }
      ] ++ extraModules;
    };
in
{
  MacBookM2Pro = mkHost {
    name = "MacBookM2Pro";
    system = "aarch64-darwin";
    hostVars = {
      user = "victor";
    };
    extraModules = [ ./m2pro.nix ];
  };

  # MacMini (Intel) is disabled: the machine now runs NixOS, see ./hosts/mini
  # MacMini = mkHost {
  #   name = "MacMini";
  #   system = "x86_64-darwin";
  #   hostVars = {
  #     user = "admin";
  #   };
  #   extraModules = [ ./mini.nix ];
  # };
}
