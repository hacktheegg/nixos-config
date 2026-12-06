{ config, lib, ... }:

let
  cfg = config.omelette.containers.qbittorrent;
  mountpoint = "/mount";
in
{
  options.omelette.containers.qbittorrent = {
    enable = lib.mkEnableOption "Qbittorrent Container";
    profileDir = lib.mkOption {
      type = lib.types.str;
      #       default = false;
      example = "/var/lib/qBittorrent";
      description = "Qbittorrent Profile Directory";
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
    webPort = lib.mkOption {
      type = lib.types.addCheck lib.types.int (x: x >= 0 && x <= 65535);
      default = 8080;
      example = 1284;
      description = "Web port for Qbittorrent.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = lib.optionals cfg.enable [
      "d ${cfg.profileDir} 0755 qbittorrent qbittorrent -"
    ];
    containers.qbittorrent = {
      autoStart = true;
      bindMounts = {
        profileDir = lib.mkIf cfg.enable {
          hostPath = cfg.profileDir;
          isReadOnly = false;
          mountPoint = "${mountpoint}/profile";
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
          qbittorrent = {
            enable = true;
            profileDir = "${mountpoint}/profile";
            openFirewall = true;
            webuiPort = cfg.webPort;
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
                  FinishedTorrentExportDirectory = "/media/backups/qbittorrent/dot-torrents";
                  GlobalDLSpeedLimit = 1024;
                  GlobalMaxSeedingMinutes = 129600;
                  GlobalUPSpeedLimit = 4096;
                  Preallocation = true;
                  QueueingSystemEnabled = false;
                  ReannounceWhenAddressChanged = true;
                  SeedChokingAlgorithm = "RoundRobin";
                  SuggestMode = true;
                  TempPath = "/cache/qbittorrent/incomplete";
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
#     networking.firewall.allowedTCPPorts = [
#       cfg.webPort
#     ];
  };
}
