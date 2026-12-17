#
#  Run the T3 Code server as a NixOS-managed user service
#
#  flake.nix
#   └─ ./hosts
#       └─ ./mini
#           └─ default.nix
#               └─ ../../modules/services
#                   └─ t3code.nix *
#

{ config, pkgs, vars, ... }:

let
  userHome = config.users.users.${vars.user}.home;
  t3Home = "${userHome}/.t3";
in
{
  # This mirrors the effective environment of the t3-managed unit. The old
  # launcher read `${t3Home}/service.env` and injected it into the server, so
  # direct `t3 serve` needs EnvironmentFile to keep settings like T3CODE_LAN.
  # T3_BOOT_SERVICE_UNIT is kept for parity; it is not the launcher context.
  systemd.user.services.t3code = {
    description = "T3 Code server";
    wantedBy = [ "default.target" ];

    startLimitIntervalSec = 300;
    startLimitBurst = 5;

    environment = {
      T3CODE_HOME = t3Home;
      T3_BOOT_SERVICE_UNIT = "t3code.service";
    };

    serviceConfig = {
      Type = "simple";
      WorkingDirectory = userHome;
      EnvironmentFile = "-${t3Home}/service.env";
      ExecStart = "${pkgs.t3code}/bin/t3 serve";
      Restart = "always";
      RestartSec = 5;
      KillMode = "mixed";
      OOMPolicy = "continue";
      CPUWeight = 1000;
      IOWeight = 1000;
      MemoryLow = "1536M";
      OOMScoreAdjust = 100;
      StandardOutput = "append:${t3Home}/userdata/logs/boot-service.log";
      StandardError = "append:${t3Home}/userdata/logs/boot-service.log";
    };
  };
}
