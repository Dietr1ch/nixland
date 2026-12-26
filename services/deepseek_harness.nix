{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.deepseek-harness;
in
{
  options = {
    services.deepseek-harness = {
      enable = lib.mkEnableOption "DeepSeek Harness Web UI";

      port = lib.mkOption {
        description = "Port for the DeepSeek Harness Web UI to listen on.";
        type = lib.types.port;
        default = 3080;
      };
    };
  };

  config = lib.mkIf cfg.enable {

    systemd = {
      user = {
        services = {

          "deepseek-harness" = {

            Unit = {
              Description = "DeepSeek Harness Web UI";
              After = [ "network.target" ];
              Wants = [ "network.target" ];
            };

            # man:systemd.unit (Specifiers)
            # man:systemd.exec
            Service = {
              ExecStart = lib.concatStringsSep " " [
                "${pkgs.deepseek-harness}/bin/dsh web"
                "--no-open"
                "--port ${toString cfg.port}"
              ];
              Restart = "on-failure";
              RestartSec = 5;

              # Hardening
              # ---------

              # Sandbox the harness host process. Tool commands get a
              # per-call bwrap sandbox; this also confines the host, its MCP
              # servers and anything else it starts.
              NoNewPrivileges = true;
              CapabilityBoundingSet = "";
              ProtectSystem = "strict";

              ReadWritePaths = [
                "%h"
                "%t"
              ];

              PrivateTmp = true;
              PrivateDevices = true;
              # ProtectKernelTunables = true;
              ProtectKernelModules = true;
              ProtectControlGroups = true;
              ProtectClock = true;
              # ProtectHostname = true;
              # ProtectKernelLogs = true;
              RestrictSUIDSGID = true;
              LockPersonality = true;
              RestrictRealtime = true;
            };

            Install = {
              WantedBy = [ "default.target" ];
            };

          }; # ..systemd.user.services."deepseek-harness"

        }; # ..systemd.user.services
      }; # ..systemd.user
    }; # ..systemd

  };
}
