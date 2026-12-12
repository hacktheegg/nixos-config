{ pkgs, config, ... }:

{
  imports = [
    ./hardware-configuration.nix

    ./../../Modules
  ];

  omelette.boot.efi.enable = true;

  /*
    * 10% Music
    * 45% Movies
    * 45% Shows
  */

  age.secrets = {
    tunnel-token.file = ./Secrets/Tunnel-Token.age;
    restic-htpass = {
      file = ./Secrets/restic-htpass.age;
      owner = "nobody";
      mode = "0444";
    };
  };

  users = {
    mutableUsers = false;
    users = {
      hacktheegg = {
        isNormalUser = true;
        extraGroups = [ "wheel" "video" "audio" "networkmanager" ]; # Enable ‘sudo’ for the user.
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFXh6RiiBaXYWLo69xZS7c9d3DriJI4dVaj/fVlfNWJi nixos host key"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG3G3MXV0lULAAMHHR5vj8rOD+9mc/jAuvbbKOQ/jTrH agenix recovery"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMIxXWWsubBXn6dBMEImmiiIjuBc3Pfa5U68IFxm0ioa hacktheegg-PRIMARY"
        ];
        initialPassword = "abc";
      };
      root = {
        initialPassword = "abc";
      };

      jellyfin = {
        isSystemUser = true;
        uid = 2000;
        name = "jellyfin";
        group = "media";
      };
      starr = {
        isSystemUser = true;
        uid = 2001;
        name = "starr";
        group = "media";
      };
      qbittorrent = {
        isSystemUser = true;
        uid = 2002;
        name = "qbittorrent";
        group = "downloads";
        extraGroups = [ "media" ];
      };
    };

    groups = {
      media = { gid = 2000; name = "media"; };
      downloads = { gid = 2001; name = "downloads"; };
    };
  };

  systemd.tmpfiles.rules = [
    "d /cache/jellyfin    0755 jellyfin    media     -"
    "d /cache/starr       0755 starr       media     -"
    "d /cache/qbittorrent 0755 qbittorrent downloads -"
  ] ++ [
    "d /media/static/jellyfin 0775 jellyfin media -"
  ] ++ [
    "d /cache/qbittorrent/profile    0755 qbittorrent downloads -"
    "d /cache/qbittorrent/incomplete 0755 qbittorrent downloads -"
  ] ++ [
    "d /media/static/qbittorrent               0755 qbittorrent downloads -"
    "d /media/static/qbittorrent/starr-media   2775 qbittorrent media     -"
  ] ++ [
    "d /media/backups/qbittorrent              0755 qbittorrent downloads -"
    "d /media/backups/qbittorrent/dot-torrents 0755 qbittorrent downloads -"
  ];

#   systemd.services.media-directory-permissions = {
#     requires = [ "zfs-mount.service" ];
#     after = [ "zfs-mount.service" ];
#
#     wantedBy = [ "multi-user.target" ];
#
#     serviceConfig = {
#       Type = "oneshot";
#       RemainAfterExit = true;
#     };
#
#     script = ''
#       install -d -o root -g media -m 2775 \
#         /media/static/qbittorrent/starr-media
#     '';
#   };

  omelette = {
    containers = {
      ## Jellyfin Plugins Must Be Added Manually ##
      # - https://github.com/n00bcodr/Jellyfin-Enhanced
      # - https://github.com/jyourstone/jellyfin-smartlists-plugin
      # - https://github.com/vosmiic/jellyfin-ani-sync
      # - https://github.com/IAmParadox27/jellyfin-plugin-custom-tabs
      ## Jellyfin Plugins Must Be Added Manually ##
      jellyfin = {
        enable = true;
        dataDir = "/cache/jellyfin";
        user = config.users.users.jellyfin;
        group = config.users.groups.media;
        mounts = [
          "/media/static/jellyfin"
        ];
      };
      starr = {
        enable = true;
        dataDir = "/cache/starr";
        user = config.users.users.starr;
        group = config.users.groups.media;
        radarr = { enable = true; port = 7878; };
        sonarr = { enable = true; port = 8989; };
        lidarr = { enable = true; port = 8686; };
        prowlarr = { enable = true; port = 9696; };
        flaresolverr = { enable = true; port = 8191; };
        seerr = { enable = true; port = 5055; };
        mounts = [
          "/media/static"
        ];
      };
      qbittorrent = {
        enable = true;
        dataDir = "/cache/qbittorrent/profile";
        incompleteDir = "/cache/qbittorrent/incomplete";
        user = config.users.users.qbittorrent;
        group = config.users.groups.downloads;
        webuiPort = 1284;
        torrentingPort = 62656;
        mounts = [
          "/media/static/qbittorrent"
          "/media/backups/qbittorrent/dot-torrents"
        ];
      };
      reverse-proxy = {
        enable = false;
        cloudflared = {
          enable = false;
          token = config.age.secrets.tunnel-token.path;
        };
      };
      restic-server = {
        enable = false;
        dataDir = "/media/backups/restic/backups";
        port = 3967;
        htpasswd = config.age.secrets.restic-htpass.path;
      };
    };
    services = {
      mpd = {
        enable = false;
        dataDir = "/cache/mpd";
        musicDir = "/media/static/jellyfin/Music";
        port = 2859;
        streamPort = 6942;
      };
    };
  };

  networking.firewall.allowedTCPPorts = [
    8080 # jellyfin https
    8096 # jellyfin

    7878 # radarr
    8989 # sonarr
    8686 # lidarr
    9696 # prowlarr
    8191 # flaresolverr
    5055 # seerr

    1284 # qbittorrent
    62656 # torrenting

    3967 # restic-server

    2859 # mpd
    6942 # mpd stream

    3923 # copyparty
  ];
  networking.firewall.allowedUDPPorts = [
    62656 # torrenting
  ];


  services.comin = {
    enable = true;
    sshAllowedSignersPath = "${pkgs.writeTextFile {
      name = "allowed-signers";
      text = ''
        hacktheegg@hacktheegg.cc ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG3G3MXV0lULAAMHHR5vj8rOD+9mc/jAuvbbKOQ/jTrH agenix recovery
        hacktheegg@hacktheegg.cc ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMIxXWWsubBXn6dBMEImmiiIjuBc3Pfa5U68IFxm0ioa hacktheegg-PRIMARY
      '';
    }}";
    remotes = [
      {
        name = "origin";
        url = "https://git.hacktheegg.cc/hacktheegg/nixos-config.git";
        branches = {
          main = {
            name = "main";
            operation = "switch";
          };
          testing.name = "";
        };
      }
    ];
    repositoryType = "nix";
    systemAttr = "IdeaPad-L3";
  };

  boot = {
    supportedFilesystems = [ "zfs" ];
    zfs = {
      forceImportRoot = false;
      extraPools = [ "zmedia" ];
    };
  };
  networking.hostId = "ad3ea6e7";
  services.zfs = {
    trim.enable = false;
    autoScrub = {
      enable = true;
      interval = "monthly";
    };
  };

  system.stateVersion = "25.11";

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    IdleAction = "ignore";
  };

  ### BLANK HDMI SCREEN ###
  boot.kernelParams = [
    "video=eDP-1:d"
    "consoleblank=300"
  ];

  specialisation = {
    enable-screen = {
      inheritParentConfig = true;
      configuration = {
        boot.kernelParams = [
          "video=eDP-1:e"
        ];
        system.nixos.tags = [ "enable-screen" ];
      };
    };
  };

  ### BLANK HDMI SCREEN ###

  networking.hostName = "IdeaPad-L3"; # Define your hostname.
  networking.networkmanager.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.Policy.AutoEnable = true;
  };
  #   services.blueman.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    wireplumber = {
      enable = true;
      extraConfig."10-bluez" = {
        "monitor.bluez.properties" = {
          "bluez5.enable-sbc-xq" = true;
        };
      };
    };
  };

  security.rtkit.enable = true;

  environment.systemPackages = with pkgs; [
    bluetui
    mpv
    wiremix
#     cgminer
    waypipe
    alsa-utils

    yt-dlp
    # mpv --vo=drm --audio-device='alsa/hdmi:CARD=PCH,DEV=0' --playlist=./mpv-playlist-shuffled.txt
    coreutils-prefixed

    pulseaudioFull
  ];

  time.timeZone = "Australia/NSW";
  i18n.defaultLocale = "en_AU.UTF-8";

  nixpkgs.config.allowUnfree = true;

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
    hostKeys = [
      {
        bits = 4096;
        path = "/keys/ssh_host_rsa_key";
        type = "rsa";
      }
      {
        path = "/keys/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];
  };

  #   age.secrets.copyparty-pass = {
  #     file = ./../Secrets/test-secret.age;
  #     owner = "hacktheegg";
  #     group = "users";
  #   };

#   networking.firewall.allowedTCPPorts = [ 3923 ];

  services = {
    copyparty = {
      enable = true;
      user = "hacktheegg";
      group = "users";
      settings = {
        e2dsa = false;
        e2ts = false;
        #ipa = "127.0.";
        ah-alg = "argon2";
      };

      #extraArgs = [
      #  "--no-check"     # Skip the heavy integrity check on startup
      #  "--db-strict 0"  # Don't force a disk sync on every single write (massive speedup)
      #  "--p-reindex 0"  # Don't try to re-index existing files on start
      #];

      #accounts.hacktheegg.passwordFile = "/etc/nixos/Resources/copypartyPass";
      accounts.hacktheegg.passwordFile = "${pkgs.writeTextFile {
        name = "copypartyPass";
        text = ''
          abc
        '';
      }}";

      volumes."/" = {
        path = "/home/hacktheegg";
        access.rwmda = [ "hacktheegg" ];
        flags = {
          d2d = true;
          d2t = true;
        };
      };
    };
  };

  #   boot.kernelPackages = pkgs.linuxKernel.packages.linux_6_12;
}
