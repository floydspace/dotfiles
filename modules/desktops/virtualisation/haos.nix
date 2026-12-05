{ config, pkgs, ... }:

{
  users.users."admin".extraGroups = [ "libvirtd" ];

  environment.systemPackages = with pkgs; [ virt-manager ];

  # Bridge networking for the HAOS VM
  networking.useDHCP = false;
  networking.bridges.br0.interfaces      = [ "enp2s0f0" ];
  networking.interfaces.br0.useDHCP      = true;
  networking.interfaces.enp2s0f0.useDHCP = false;

  networking.firewall.allowedTCPPorts  = [ 8123 ];
  networking.firewall.trustedInterfaces = [ "br0" ];

  services.avahi = {
    enable       = true;
    nssmdns4     = true;
    openFirewall = true;
  };

  virtualisation.libvirtd = {
    enable            = true;
    qemu.runAsRoot    = true;
    qemu.swtpm.enable = true;
  };

  virtualisation.spiceUSBRedirection.enable = false;
}
