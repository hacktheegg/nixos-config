This device is a spare laptop that I have available and am using to practice configurations on before using on other devices

It is sometimes refered to as a 'practice-server'


Filesystems:
- Btrfs:
    - @ - /
    - @empty - / # sometimes
    - @store - /nix
    - @nixos - /etc/nixos # mirror of nixos-config repo
    - @snapshots - /.snapshots
    - @home - /home/hacktheegg
    - @keys - /keys # ssh keys for agenix
    - @cache - /cache # state
- Zfs:
    - zmedia/backups - /media/backups
    - zmedia/misc - /media/misc
    - zmedia/static - /media/static

Imparative changes needed:
- settings: Qbit
    - Copy .torrrent files to...
- settings: Jellyfin
    - setup process
    - Media Libraries (Movies Shows Music Anime)
    - plugins 
      ## Jellyfin Plugins Must Be Added Manually ##
      # - https://github.com/n00bcodr/Jellyfin-Enhanced
      # - https://github.com/jyourstone/jellyfin-smartlists-plugin
      # - https://github.com/vosmiic/jellyfin-ani-sync
      ## Jellyfin Plugins Must Be Added Manually ##
- settings: Seerr
    - 





