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
    opencode
    t3code
  ];

  programs.nix-ld.enable = true;
}
