{ config, pkgs, ... }:

{
  users.users."admin".extraGroups = [ "docker" ];

  virtualisation.docker.enable = true;
}
