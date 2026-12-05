{ config, lib, ... }:

let
  cfg = config.omelette.containers.starr;
  #   mountpoint = "/mount";
  servarrData = "/mount/starr";
in
{
  options.omelette.containers.starr = {
    enable = lib.mkEnableOption "*arr Container";
    mounts = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      #       default = false;
      example = [
        "/mount/Movies"
        "/mnt/Shows"
      ];
      description = "List of Custom Mounts";
    };
    radarr = {
      enable = lib.mkEnableOption "Radarr";
      dataDir = lib.mkOption {
        type = lib.types.str;
        #       default = false;
        example = "/var/lib/radarr/.config/NzbDrone";
        description = "Directory for Radarr Data.";
      };
      webPort = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
        default = 7878;
        example = 8080;
        description = "Web port for Radarr.";
      };
    };
    sonarr = {
      enable = lib.mkEnableOption "Sonarr";
      dataDir = lib.mkOption {
        type = lib.types.str;
        #       default = false;
        example = "/var/lib/sonarr/.config/NzbDrone";
        description = "Directory for Sonarr Data.";
      };
      webPort = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
        default = 8989;
        example = 8080;
        description = "Web port for Sonarr.";
      };
    };
    lidarr = {
      enable = lib.mkEnableOption "Lidarr";
      dataDir = lib.mkOption {
        type = lib.types.str;
        #       default = false;
        example = "/var/lib/lidarr/.config/NzbDrone";
        description = "Directory for Lidarr Data.";
      };
      webPort = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
        default = 8686;
        example = 8080;
        description = "Web port for Lidarr.";
      };
    };
    seerr = {
      enable = lib.mkEnableOption "Seerr";
      configDir = lib.mkOption {
        type = lib.types.str;
        #       default = false;
        example = "/var/lib/seerr";
        description = "Directory for Seerr Data.";
      };
      webPort = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
        default = 5055;
        example = 8080;
        description = "Web port for Seerr.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules =
      lib.optionals cfg.radarr.enable [
        "d ${cfg.radarr.dataDir} 0755 root root -"
      ]
      ++ lib.optionals cfg.sonarr.enable [
        "d ${cfg.sonarr.dataDir} 0755 root root -"
      ]
      ++ lib.optionals cfg.lidarr.enable [
        "d ${cfg.lidarr.dataDir} 0755 root root -"
      ]
      ++ lib.optionals cfg.seerr.enable [
        "d ${cfg.seerr.configDir} 0755 root root -"
      ];
    containers.starr = {
      autoStart = true;
      bindMounts = {
        radarrDataDir = lib.mkIf cfg.radarr.enable {
          hostPath = cfg.radarr.dataDir;
          isReadOnly = false;
          mountPoint = "${servarrData}/radarr/data";
        };
        sonarrDataDir = lib.mkIf cfg.sonarr.enable {
          hostPath = cfg.sonarr.dataDir;
          isReadOnly = false;
          mountPoint = "${servarrData}/sonarr/data";
        };
        lidarrDataDir = lib.mkIf cfg.lidarr.enable {
          hostPath = cfg.lidarr.dataDir;
          isReadOnly = false;
          mountPoint = "${servarrData}/lidarr/data";
        };
        seerrConfigDir = lib.mkIf cfg.seerr.enable {
          hostPath = cfg.seerr.configDir;
          isReadOnly = false;
          mountPoint = "${servarrData}/seerr/data";
        };
      }
      // lib.listToAttrs (
        lib.imap0 (i: path: {
          name = "mount${toString i}";
          value = {
            hostPath = path;
            isReadOnly = false;
            mountPoint = path;
          };
        }) cfg.mounts
      );

      config = { ... }: {
        system.stateVersion = "25.11";
        services = {
          radarr = lib.mkIf cfg.radarr.enable {
            enable = true;
            dataDir = "${servarrData}/radarr/data";
            openFirewall = true;
            settings.server.port = cfg.radarr.webPort;
          };
          sonarr = lib.mkIf cfg.sonarr.enable {
            enable = true;
            dataDir = "${servarrData}/sonarr/data";
            openFirewall = true;
            settings.server.port = cfg.sonarr.webPort;
          };
          lidarr = lib.mkIf cfg.lidarr.enable {
            enable = true;
            dataDir = "${servarrData}/lidarr/data";
            openFirewall = true;
            settings.server.port = cfg.lidarr.webPort;
          };
          seerr = lib.mkIf cfg.seerr.enable {
            enable = true;
            configDir = "${servarrData}/seerr/data";
            openFirewall = true;
            port = cfg.seerr.webPort;
          };
        };
        users.groups.seerr = {};
        users.users.seerr = {
          isSystemUser = true;
          group = "seerr";
          home = "${servarrData}/seerr/data";
          createHome = false;
        };
        systemd.services.seerr.serviceConfig = {
          DynamicUser = lib.mkForce false;
          User = "seerr";
          Group = "seerr";
          ReadWritePaths = [
            "${servarrData}/seerr/data"
          ];
        };

        services.resolved.enable = true;
        networking.useHostResolvConf = false;
      };
    };
#     networking.firewall.allowedTCPPorts =
#       lib.optionals cfg.radarr.enable [
#         cfg.radarr.webPort
#       ]
#       ++ lib.optionals cfg.sonarr.enable [
#         cfg.sonarr.webPort
#       ]
#       ++ lib.optionals cfg.lidarr.enable [
#         cfg.lidarr.webPort
#       ];
  };
}
