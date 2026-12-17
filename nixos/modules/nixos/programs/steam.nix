{ config, pkgs, inputs, ... }:

{
  programs.steam = {
    enable = true;
    package = pkgs.steamWithMillennium;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
}
