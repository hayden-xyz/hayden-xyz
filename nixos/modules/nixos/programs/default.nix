{ config, pkgs, inputs, ... }:

{
  imports = [
    ./apps.nix
    ./discord.nix
    ./gaming.nix
    ./git.nix
    ./gnupg.nix
    ./steam.nix
  ];
}
