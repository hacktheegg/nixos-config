{ config, lib, ... }:
{

  imports = [
    ./jellyfin.nix
    ./starr.nix
    ./qbittorrent.nix
    ./restic-server.nix
    ./reverse-proxy.nix
  ];
}
