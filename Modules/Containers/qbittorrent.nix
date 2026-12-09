{ config, lib, ... }:

let
  cfg = config.omelette.containers.qbittorrent;
  mountpoint = "/mount";
in
{
  options.omelette.containers.qbittorrent = {
    enable = lib.mkEnableOption "Qbittorrent Container";
    dataDir = lib.mkOption {
      type = lib.types.str;
      #       default = false;
      example = "/cache/qBittorrent/profile";
      description = "Directory for QBittorrent Container";
    };
    incompleteDir = lib.mkOption {
      type = lib.types.str;
      #       default = false;
      example = "/cache/qBittorrent/incomplete";
      description = "Directory for Incomplete Torrents";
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
    webuiPort = lib.mkOption {
      type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
      default = 8080;
      example = 1284;
      description = "Web port for Qbittorrent.";
    };
    torrentingPort = lib.mkOption {
      type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
      default = 8080;
      example = 1284;
      description = "Torrenting port for Qbittorrent.";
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
    containers.qbittorrent = {
      autoStart = true;
      privateUsers = "no";
      bindMounts = {
        dataDir = lib.mkIf cfg.enable {
          hostPath = cfg.dataDir;
          isReadOnly = false;
          mountPoint = "${mountpoint}/qbittorrent";
        };
        incompleteDir = lib.mkIf cfg.enable {
          hostPath = cfg.incompleteDir;
          isReadOnly = false;
          mountPoint = "${mountpoint}/incomplete";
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
#         systemd.tmpfiles.rules = [
#           "d ${mountpoint}/qbittorrent/profile 0755 ${cfg.user.name} ${cfg.group.name} -"
#         ];
        users = {
          users.${cfg.user.name} = cfg.user;
          groups.${cfg.group.name} = cfg.group;
        };
        system.stateVersion = "25.11";

        systemd.services.qbittorrent.serviceConfig = { UMask = "0002"; };

        services = {
          qbittorrent = {
            enable = true;
            group = cfg.group.name;
            openFirewall = true;
            profileDir = "${mountpoint}/qbittorrent";
            torrentingPort = cfg.torrentingPort;
            user = cfg.user.name;
            webuiPort = cfg.webuiPort;

            serverConfig = {
              BitTorrent = {
                MergeTrackersEnabled = true;
                Session = {
                  AddExtensionToIncompleteFiles = true;
                  AddTorrentStopped = true;
                  AddTrackersFromURLEnabled = true;
                  AdditionalTrackersURL = "https://raw.githubusercontent.com/ngosang/trackerslist/master/trackers_all_udp.txt";
                  AlternativeGlobalDLSpeedLimit = 8192;
                  AlternativeGlobalUPSpeedLimit = 1024;
                  ChokingAlgorithm = "RateBased";
                  DisableAutoTMMByDefault = false;
                  DisableAutoTMMTriggers = {
                    CategorySavePathChanged = false;
                    DefaultSavePathChanged = false;
                  };
#                   FinishedTorrentExportDirectory = "/media/backups/qbittorrent/dot-torrents";
                  GlobalDLSpeedLimit = 1024;
                  GlobalMaxSeedingMinutes = 129600;
                  GlobalUPSpeedLimit = 4096;
                  Preallocation = true;
                  QueueingSystemEnabled = false;
                  ReannounceWhenAddressChanged = true;
                  SeedChokingAlgorithm = "RoundRobin";
                  SuggestMode = true;
                  TempPath = "${mountpoint}/incomplete";
                  TempPathEnabled = true;
                  TorrentContentLayout = "Subfolder";
                  TorrentStopCondition = "MetadataReceived";
                  UseCategoryPathsInManualMode = true;
                };
              };
              Core = {
                AutoDeleteAddedTorrentFile = "Never";
              };
              Preferences = {
                Advanced.RecheckOnCompletion = true;
              };
            };
          };
        };
        services.resolved.enable = true;
        networking.useHostResolvConf = false;
      };
    };
  };
}
