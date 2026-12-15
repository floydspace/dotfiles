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
    # TODO(mini): move opencode/t3code to Home Manager packages (like darwin/modules/ai-tools.nix)
    opencode
    t3code
  ];

  programs.nix-ld.enable = true;
}
