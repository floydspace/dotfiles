{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    gh
    gnumake
    nh
    git
    vim
    wget
    htop
    tcpdump
  ];

  programs.nix-ld.enable = true;
}
