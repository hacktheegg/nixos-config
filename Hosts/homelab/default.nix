{ pkgs, config, ... }:

{
  imports = [
#     ./hardware-configuration.nix

    ./../../Modules
  ];

  omelette = {
    containers = {
      ## Jellyfin Plugins Must Be Added Manually ##
      # - https://github.com/n00bcodr/Jellyfin-Enhanced
      # - https://github.com/jyourstone/jellyfin-smartlists-plugin
      # - https://github.com/vosmiic/jellyfin-ani-sync
      ## Jellyfin Plugins Must Be Added Manually ##
      jellyfin = {};
      media = {};
      reverse-proxy = {};
      qbittorrent = {};
      restic-server = {};
    };
    services = {
      mpd = {};
    };
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.comin = {};

  boot = {
    supportedFilesystems = [ "zfs" ];
    zfs = {};
  };
  services.zfs = {};

  time.timeZone = "Australia/NSW";
  i18n.defaultLocale = "en_AU.UTF-8";

  networking = {
    hostName = "IdeaPad-L3";
  };

  system.stateVersion = "25.11";
}
