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
    # TODO(mini): move AI tools to Home Manager packages (like darwin/modules/ai-tools.nix)
    codex
    github-copilot-cli
    opencode
    t3code
  ];

  programs.nix-ld = {
    enable = true;
    # Libraries for T3's downloaded Chromium (t3 browser setup)
    libraries = with pkgs; [
      glib
      nspr
      nss
      atk
      at-spi2-atk
      at-spi2-core
      dbus
      expat
      libgbm
      libxkbcommon
      udev
      alsa-lib
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxcb
    ];
  };
}
