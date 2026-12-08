{ config, lib, ... }:

let
  cfg = config.omelette.containers.jellyfin;
  mountpoint = "/mount";
in
{
  options.omelette.containers.jellyfin = {
    enable = lib.mkEnableOption "Jellyfin Container";
    dataDir = lib.mkOption {
      type = lib.types.str;
      #       default = false;
      example = "/cache/jellyfin";
      description = "Directory for Jellyfin Container.";
    };
    user = lib.mkOption {
      type = lib.types.str;
      #       default = false;
      example = "jellyfin";
      description = "Service User used in the Container";
    };
    group = lib.mkOption {
      type = lib.types.str;
      #       default = false;
      example = "media";
      description = "Service Group used in the Container";
    };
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
    containers.jellyfin = {
      autoStart = true;
      privateUsers = "no";
      bindMounts = {
        dataDir = {
          hostPath = cfg.dataDir;
          isReadOnly = false;
          mountPoint = "${mountpoint}/jellyfin";
        };
      }
      // lib.listToAttrs (
        lib.imap0 (i: path: {
          name = "mount${toString i}";
          value = {
            hostPath = path;
            isReadOnly = true;
            mountPoint = path;
          };
        }) cfg.mounts
      );

      config = { ... }: {
        systemd.tmpfiles.rules = [
          "d ${mountpoint}/jellyfin/cache  0755 ${cfg.user} ${cfg.group} -"
          "d ${mountpoint}/jellyfin/config 0755 ${cfg.user} ${cfg.group} -"
          "d ${mountpoint}/jellyfin/data   0755 ${cfg.user} ${cfg.group} -"
        ];
        system.stateVersion = "25.11";
        services.jellyfin = {
          cacheDir = "${mountpoint}/jellyfin/cache";
          configDir = "${mountpoint}/jellyfin/config";
          dataDir = "${mountpoint}/jellyfin/data";
          enable = true;
          group = cfg.group;
          openFirewall = true;
          user = cfg.user;
        };
        services.resolved.enable = true;
        networking.useHostResolvConf = false;
      };
    };
  };
}
