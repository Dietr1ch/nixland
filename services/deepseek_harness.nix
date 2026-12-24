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

            Service = {
              ExecStart = lib.concatStringsSep " " [
                "${pkgs.deepseek-harness}/bin/dsh web"
                "--no-open"
                "--port ${toString cfg.port}"
              ];
              Restart = "on-failure";
              RestartSec = 5;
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
