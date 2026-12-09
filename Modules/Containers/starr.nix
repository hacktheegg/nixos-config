{ config, lib, ... }:

let
  cfg = config.omelette.containers.starr;
  mountpoint = "/mount";
#   servarrData = "/mount";

  mkOptionStarr = name: port: {
    enable = lib.mkEnableOption name;
    port = lib.mkOption {
      type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
      default = port;
      example = 8080;
      description = "Web port for ${name}.";
    };
  };

#   mkServiceUser = dataPath: userID: {
#     isSystemUser = true;
#     group = lib.mkForce "starr";
#     createHome = false;
#     uid = lib.mkForce userID;
#     home = lib.mkForce dataPath;
#   };
#   mkServiceConfig = dataPath: user: {
#     User = user;
#     Group = lib.mkForce "starr";
#     ReadWritePaths = cfg.mounts ++ [ dataPath ];
#     UMask = lib.mkForce "0002";
#     DynamicUser = lib.mkForce false;
#   };
in
{
  options.omelette.containers.starr = {
    enable = lib.mkEnableOption "*arr Container";
    dataDir = lib.mkOption {
      type = lib.types.str;
      #       default = false;
      example = "/cache/starr";
      description = "Directory for Starr Container.";
    };
    user = lib.mkOption {
      type = lib.types.attrs;
      #       default = false;
      #       example = "jellyfin";
      description = "Service User used in the Container";
    };
    group = lib.mkOption {
      type = lib.types.attrs;
      #       default = false;
      #       example = "media";
      description = "Service Group used in the Container";
    };
    radarr = mkOptionStarr "Radarr" 7878;
    sonarr = mkOptionStarr "Sonarr" 8989;
    lidarr = mkOptionStarr "Lidarr" 8686;
    prowlarr = mkOptionStarr "Prowlarr" 9696;
    flaresolverr = mkOptionStarr "Flaresolverr" 8191;
    seerr = mkOptionStarr "Seerr" 5055;
    mounts = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      #       default = false;
      example = [
        "/mount/Movies"
        "/mnt/Shows"
      ];
      description = "List of Custom Mounts";
    };
  };

  config = lib.mkIf cfg.enable {
    containers.starr = {
      autoStart = true;
      privateUsers = "no";
      bindMounts = {
        dataDir = {
          hostPath = cfg.dataDir;
          isReadOnly = false;
          mountPoint = "${mountpoint}/starr";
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
        systemd.tmpfiles.rules = lib.optionals cfg.radarr.enable [
          "d ${mountpoint}/starr/radarr 0755 ${cfg.user.name} ${cfg.group.name} -"
        ] ++ lib.optionals cfg.sonarr.enable [
          "d ${mountpoint}/starr/sonarr 0755 ${cfg.user.name} ${cfg.group.name} -"
        ] ++ lib.optionals cfg.lidarr.enable [
          "d ${mountpoint}/starr/lidarr 0755 ${cfg.user.name} ${cfg.group.name} -"
        ] ++ lib.optionals cfg.prowlarr.enable [
          "d ${mountpoint}/starr/prowlarr 0755 ${cfg.user.name} ${cfg.group.name} -"
        ] ++ lib.optionals cfg.seerr.enable [
          "d ${mountpoint}/starr/seerr 0755 ${cfg.user.name} ${cfg.group.name} -"
        ];
        users = {
          users.containerUser = cfg.user;
          groups.containerGroup = cfg.group;
        };
        system.stateVersion = "25.11";

        services = {
          radarr = lib.mkIf cfg.radarr.enable {
            dataDir = "${mountpoint}/starr/radarr";
            enable = true;
            group = cfg.group.name;
            openFirewall = true;
            settings.server.port = cfg.radarr.port;
            user = cfg.user.name;
          };
          sonarr = lib.mkIf cfg.sonarr.enable {
            dataDir = "${mountpoint}/starr/sonarr";
            enable = true;
            group = cfg.group.name;
            openFirewall = true;
            settings.server.port = cfg.sonarr.port;
            user = cfg.user.name;
          };
          lidarr = lib.mkIf cfg.lidarr.enable {
            dataDir = "${mountpoint}/starr/lidarr";
            enable = true;
            group = cfg.group.name;
            openFirewall = true;
            settings.server.port = cfg.lidarr.port;
            user = cfg.user.name;
          };
          prowlarr = lib.mkIf cfg.prowlarr.enable {
            dataDir = "${mountpoint}/starr/prowlarr";
            enable = true;
#             group = cfg.group.name;
            openFirewall = true;
            settings.server.port = cfg.prowlarr.port;
#             user = cfg.user.name;
          };
          flaresolverr = lib.mkIf cfg.flaresolverr.enable {
#             dataDir = "${mountpoint}/starr/flaresolverr";
            enable = true;
#             group = cfg.group.name;
            openFirewall = true;
            port = cfg.flaresolverr.port;
#             user = cfg.user.name;
          };
          seerr = lib.mkIf cfg.seerr.enable {
            configDir = "${mountpoint}/starr/seerr";
            enable = true;
#             group = cfg.group.name;
            openFirewall = true;
            port = cfg.seerr.port;
#             user = cfg.user.name;
          };
        };

        systemd.services = {
          prowlarr.serviceConfig = {
            User = cfg.user.name;
            Group = cfg.group.name;
          };
          flaresolverr.serviceConfig = {
            User = cfg.user.name;
            Group = cfg.group.name;
          };
          seerr.serviceConfig = {
            User = cfg.user.name;
            Group = cfg.group.name;
            ReadWritePaths = [ # because ProtectSystem=strict
              "${mountpoint}/starr/seerr"
            ];
          };
        };

        services.resolved.enable = true;
        networking.useHostResolvConf = false;
      };
    };
  };
}
