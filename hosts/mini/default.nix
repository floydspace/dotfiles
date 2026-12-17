#
#  Specific system configuration settings for the Mac mini running NixOS
#
#  flake.nix
#   ├─ ./hosts
#   │   ├─ default.nix
#   │   └─ ./mini
#   │       ├─ default.nix *
#   │       └─ hardware-configuration.nix
#   └─ ./modules
#       ├─ ./desktops (+ ./virtualisation)
#       ├─ ./programs
#       └─ ./services
#
{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ]
  ++ (import ../../modules/desktops)
  ++ (import ../../modules/desktops/virtualisation)
  ++ (import ../../modules/programs)
  ++ (import ../../modules/services);


  # Bootloader
  boot.loader.systemd-boot.enable      = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.openssh.enable = true;
  services.openssh.ports = [ 22 8080 ];
  services.openssh.settings = {
    PermitRootLogin = "prohibit-password";
    AllowUsers = [ "admin" ];
  };
  networking.firewall.allowedTCPPorts = [ 22 8080 3773 ]; # 3773: T3 Code LAN access
  systemd.services.NetworkManager-wait-online.enable = false;

  environment.variables.NH_OS_FLAKE = "/etc/nixos#mini";

  zramSwap.enable = true;

  # See: man configuration.nix -> system.stateVersion
  system.stateVersion = "26.05";
}
