{ pkgs, config, ... }:

# let
#   ntfyLogin = pkgs.writeShellScript "ntfy-ssh-login" ''
#     (
#       ${pkgs.curl}/bin/curl -fsS \
#         -H "Title: SSH login" \
#         -d "SSH login: user=$PAM_USER host=$(hostname) from=$PAM_RHOST" \
#         https://ntfy.example.com/device-logins
#     ) &
#   '';
# in
{
  imports = [
    ./hardware-configuration.nix

    ./../../Modules
  ];

  omelette.boot.efi.enable = true;

  omelette.services.update-alert = {
    enable = false;
    url = config.age.secrets.ntfy-url.path;
    credentials = config.age.secrets.ntfy-creds.path;
  };

#   age.secrets.ntfy-creds = {
#     file = ./../Thinkpad-T460/Secrets/ntfy-creds.age;
#     owner = "nobody";
#     mode = "0400";
#   };
#   age.secrets.ntfy-url = {
#     file = ./../Thinkpad-T460/Secrets/ntfy-url.age;
#     owner = "nobody";
#     mode = "0400";
#   };

  /*
    * 10% Music
    * 45% Movies
    * 45% Shows
  */

  age.secrets = {
    ntfy-creds = {
      file = ./../Thinkpad-T460/Secrets/ntfy-creds.age;
      owner = "nobody";
      mode = "0400";
    };
    ntfy-url = {
      file = ./../Thinkpad-T460/Secrets/ntfy-url.age;
      owner = "nobody";
      mode = "0400";
    };
    tunnel-token.file = ./Secrets/Tunnel-Token.age;
    restic-htpass = {
      file = ./Secrets/restic-htpass.age;
      owner = "nobody";
      mode = "0444";
    };
  };

  omelette = {
    containers = {
      ## Jellyfin Plugins Must Be Added Manually ##
      # - https://github.com/n00bcodr/Jellyfin-Enhanced
      # - https://github.com/jyourstone/jellyfin-smartlists-plugin
      # - https://github.com/vosmiic/jellyfin-ani-sync
      ## Jellyfin Plugins Must Be Added Manually ##
      jellyfin = {
        enable = true;
        cacheDir = "/cache/jellyfin/cache";
        configDir = "/cache/jellyfin/config";
        dataDir = "/cache/jellyfin/data";
        mounts = [
          "/media/static/jellyfin/Anime"
          "/media/static/jellyfin/Movies"
          "/media/static/jellyfin/Music"
          "/media/static/jellyfin/Shows"
        ];
      };
      starr = {
        enable = true;
        mounts = [
          "/media/static"
        ];
        GroupID = 990;
        radarr = {
          enable = true;
          dataDir = "/cache/starr/radarr/data";
          webPort = 7878;
        };
        sonarr = {
          enable = true;
          dataDir = "/cache/starr/sonarr/data";
          webPort = 8989;
        };
        lidarr = {
          enable = true;
          dataDir = "/cache/starr/lidarr/data";
          webPort = 8686;
        };
        prowlarr = {
          enable = true;
          dataDir = "/cache/starr/prowlarr/data";
          webPort = 9696;
        };
        flaresolverr = {
          enable = true;
          port = 8191;
        };
        seerr = {
          enable = true;
          configDir = "/cache/starr/seerr/data";
          webPort = 5055;
        };
      };
      reverse-proxy = {
        enable = true;
        cloudflared = {
          enable = true;
          token = config.age.secrets.tunnel-token.path;
        };
      };
      qbittorrent = {
        enable = true;
        profileDir = "/cache/qbittorrent/profileDir";
        mounts = [
          "/media/static/qbittorrent"
          "/cache/qbittorrent/incomplete"
          "/media/backups/qbittorrent/dot-torrents"
        ];
        webPort = 1284;
      };
      restic-server = {
        enable = true;
        dataDir = "/media/backups/restic/backups";
        port = 3967;
        htpasswd = config.age.secrets.restic-htpass.path;
      };
    };
    services = {
      mpd = {
        enable = true;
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

    3967 # restic-server

    2859 # mpd
    6942 # mpd stream

    3923 # copyparty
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



#   services.ntfy-sh = {
#     enable = true;
#
#     settings = {
#       base-url = "https://ntfy.hacktheegg.cc";
#       listen-http = ":80";
#       behind-proxy = true;
#     };
#   };
  #   security.pam.services.sshd.rules.session.ntfy-login = {
  #     order = 1500;
  #     control = "optional";
  #     modulePath = "${pkgs.pam_exec}/lib/security/pam_exec.so";
  #     args = "${ntfyLogin}";
  #   };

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

  users.users = {
    hacktheegg = {
      isNormalUser = true;
      extraGroups = [ "wheel" "video" "audio" ]; # Enable ‘sudo’ for the user.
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
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  #   services.openssh = {
  #     enable = true;
  #     hostKeys = [
  #       {
  #         path = "/etc/ssh/ssh_host_ed25519_key";
  #         type = "ed25519";
  #       }
  #     ];
  #   };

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
