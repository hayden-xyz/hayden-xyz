{ config, pkgs, inputs, ... }:

{
  imports = [ <plasma-manager/modules> ];
  # =============== #
  programs.plasma = {
    enable = true;
    # high level settings #
    workspace = {};
  };
}
