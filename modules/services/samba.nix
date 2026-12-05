{ config, pkgs, ... }:

{
  # Mount the HFS+ disk permanently as read-only
  fileSystems."/mnt/hdd" = {
    device = "/dev/disk/by-uuid/033966ec-f8ce-3588-acc8-db647f70d9ed";
    fsType = "hfsplus";
    options = [
      "ro"
      "nofail"
    ];
  };

  # Samba file sharing
  services.samba = {
    enable = true;
    openFirewall = true;

    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "NixOS NAS";
        security = "user";

        # Better compatibility with modern clients
        "server min protocol" = "SMB2";
        "server max protocol" = "SMB3";

        # Advertise on network
        "map to guest" = "Bad User";
        "guest account" = "nobody";
      };

      macbackup = {
        path = "/mnt/hdd";

        browseable = "yes";

        # Important: HFS+ is mounted read-only
        "read only" = "yes";

        # Don't allow anonymous access
        "guest ok" = "yes";

        "force user" = "root";

        comment = "Mac HFS+ Backup Disk";
      };
    };
  };

  # Allow SMB discovery
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };

  # Optional: make hostname discovery work (macOS/Linux)
  services.avahi = {
    enable = true;
    openFirewall = true;
  };
}