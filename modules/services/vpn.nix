{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [ wireguard-tools ];

  networking.wireguard.interfaces.wg0 = {
    ips            = [ "10.100.0.1/24" ];
    listenPort     = 51820;
    privateKeyFile = "/etc/wireguard/server.key";
    peers = [
      {
        # iPhone
        publicKey  = "VsPluj1OST9KEuhPgwuTgjFOlMVorWVPdG42I6QYIQw=";
        allowedIPs = [ "10.100.0.2/32" ];
      }
      {
        # Varvara
        publicKey  = "u9ScNkZXKXycKOi/L+zsdLt5hN5iciKWanyIgPKKXA0=";
        allowedIPs = [ "10.100.0.10/32" ];
      }
      {
        # Anton
        publicKey  = "9gvk4SJp/u+VJqK+lKRNAlQxDrkLx0taetMF8DNUEnA=";
        allowedIPs = [ "10.100.0.23/32" ];
      }
    ];
  };

  networking.nat = {
    enable             = true;
    externalInterface  = "br0";
    internalInterfaces = [ "wg0" ];
  };

  networking.firewall.allowedUDPPorts = [ 51820 ];
  networking.firewall.trustedInterfaces = [ "wg0" ];
  networking.firewall.checkReversePath  = "loose";

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward"          = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };
}
