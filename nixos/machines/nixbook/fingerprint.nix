{ config, pkgs, lib, inputs, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      libfprint = prev.libfprint.overrideAttrs (old: {
        pname = "${old.pname}-sdcp";
        src = inputs.libfprint-sdcp;
      });
      # Skip checkPhase if upstream virtual-device tests fail against the patched driver
      fprintd = prev.fprintd.overrideAttrs (old: {
        doCheck = false;
      });
    })
  ];
  services.fprintd = {
    enable = true;
    tod.enable = false;
  };
}
