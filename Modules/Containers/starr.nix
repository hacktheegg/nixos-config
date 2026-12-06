{ config, lib, ... }:

let
  cfg = config.omelette.containers.starr;
  #   mountpoint = "/mount";
  servarrData = "/mount/starr";

  mkServiceUser = dataPath: userID: {
    isSystemUser = true;
    group = lib.mkForce "starr";
    createHome = false;
    uid = lib.mkForce userID;
    home = lib.mkForce dataPath;
  };
  mkServiceConfig = dataPath: user: {
    User = user;
    Group = lib.mkForce "starr";
    ReadWritePaths = cfg.mounts ++ [ dataPath ];
    UMask = lib.mkForce "0002";
    DynamicUser = lib.mkForce false;
  };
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
    GroupID = lib.mkOption {
      type = lib.types.int;
      #       default = false;
      example = 990;
      description = "Starr group GID";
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
    prowlarr = {
      enable = lib.mkEnableOption "Prowlarr";
      dataDir = lib.mkOption {
        type = lib.types.str;
        #       default = false;
        example = "/var/lib/prowlarr";
        description = "Directory for Prowlarr Data.";
      };
      webPort = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
        default = 9696;
        example = 8080;
        description = "Web port for Prowlarr.";
      };
    };
    flaresolverr = {
      enable = lib.mkEnableOption "Flaresolverr";
      port = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
        default = 8191;
        example = 8080;
        description = "Port for Flaresolverr.";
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
        "d ${cfg.radarr.dataDir} 0775 root starr -"
      ]
      ++ lib.optionals cfg.sonarr.enable [
        "d ${cfg.sonarr.dataDir} 0775 root starr -"
      ]
      ++ lib.optionals cfg.lidarr.enable [
        "d ${cfg.lidarr.dataDir} 0775 root starr -"
      ]
      ++ lib.optionals cfg.prowlarr.enable [
        "d ${cfg.prowlarr.dataDir} 0775 root starr -"
      ]
      ++ lib.optionals cfg.seerr.enable [
        "d ${cfg.seerr.configDir} 0775 root starr -"
      ];
    users.groups.starr.gid = cfg.GroupID;
    containers.starr = {
      autoStart = true;
      privateUsers = "no";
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
        prowlarrDataDir = lib.mkIf cfg.prowlarr.enable {
          hostPath = cfg.prowlarr.dataDir;
          isReadOnly = false;
          mountPoint = "${servarrData}/prowlarr/data";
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

        users.groups.starr.gid = cfg.GroupID;

        users.users = {
          radarr = lib.mkIf cfg.radarr.enable ( mkServiceUser "${servarrData}/radarr/data" 991 );
          sonarr = lib.mkIf cfg.sonarr.enable ( mkServiceUser "${servarrData}/sonarr/data" 992 );
          lidarr = lib.mkIf cfg.lidarr.enable ( mkServiceUser "${servarrData}/lidarr/data" 993 );
          prowlarr = lib.mkIf cfg.prowlarr.enable ( mkServiceUser "${servarrData}/prowlarr/data" 994 );
          seerr = lib.mkIf cfg.seerr.enable ( mkServiceUser "${servarrData}/seerr/data" 995 );
        };

        systemd.services = {
          radarr.serviceConfig = lib.mkIf cfg.radarr.enable ( mkServiceConfig "${servarrData}/radarr/data" "radarr" );
          sonarr.serviceConfig = lib.mkIf cfg.sonarr.enable ( mkServiceConfig "${servarrData}/sonarr/data" "sonarr" );
          lidarr.serviceConfig = lib.mkIf cfg.lidarr.enable ( mkServiceConfig "${servarrData}/lidarr/data" "lidarr" );
          prowlarr.serviceConfig = lib.mkIf cfg.prowlarr.enable ( mkServiceConfig "${servarrData}/prowlarr/data" "prowlarr" );
          seerr.serviceConfig = lib.mkIf cfg.seerr.enable ( mkServiceConfig "${servarrData}/seerr/data" "seerr" );
        };

        services.radarr = lib.mkIf cfg.radarr.enable {
          enable = true;
          dataDir = "${servarrData}/radarr/data";
          openFirewall = true;
          settings.server.port = cfg.radarr.webPort;
        };
        services.sonarr = lib.mkIf cfg.sonarr.enable {
          enable = true;
          dataDir = "${servarrData}/sonarr/data";
          openFirewall = true;
          settings.server.port = cfg.sonarr.webPort;
        };
        services.lidarr = lib.mkIf cfg.lidarr.enable {
          enable = true;
          dataDir = "${servarrData}/lidarr/data";
          openFirewall = true;
          settings.server.port = cfg.lidarr.webPort;
        };
        services.prowlarr = lib.mkIf cfg.prowlarr.enable {
          enable = true;
          dataDir = "${servarrData}/prowlarr/data";
          openFirewall = true;
          settings.server.port = cfg.prowlarr.webPort;
        };
        services.flaresolverr = lib.mkIf cfg.flaresolverr.enable {
          enable = true;
          openFirewall = true;
          settings.server.port = cfg.flaresolverr.webPort;
        };
        services.seerr = lib.mkIf cfg.seerr.enable {
          enable = true;
          configDir = "${servarrData}/seerr/data";
          openFirewall = true;
          port = cfg.seerr.webPort;
        };

        services.resolved.enable = true;
        networking.useHostResolvConf = false;
      };
    };
  };
}
