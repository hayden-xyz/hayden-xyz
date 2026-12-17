{ config, pkgs, inputs, ... }:

let
  kernelPackages = config.boot.kernelPackages;

  ov02c10-galaxybook = pkgs.stdenv.mkDerivation {
    pname = "ov02c10-galaxybook";
    version = "0.1";
    src = inputs.ov02c10-fix;

    nativeBuildInputs = kernelPackages.kernel.moduleBuildDependencies;

    buildPhase = ''
      cat > Makefile <<EOF
      obj-m += ov02c10.o
      EOF
      make -C ${kernelPackages.kernel.dev}/lib/modules/${kernelPackages.kernel.modDirVersion}/build M=$PWD modules
    '';

    installPhase = ''
      install -D ov02c10.ko $out/lib/modules/${kernelPackages.kernel.modDirVersion}/extra/ov02c10.ko
    '';
  };
in
{
  # Load the patched ov02c10 module instead of the stock one
  boot.extraModulePackages = [ ov02c10-galaxybook ];
  boot.kernelModules = [ "ov02c10" ];

  # Ensure Intel IPU6 firmware & libcamera/PipeWire packages are available
  hardware.enableRedistributableFirmware = true;
  environment.systemPackages = with pkgs; [
    libcamera
    libcamera-qcam
    v4l-utils
  ];

  services.pipewire = {
    wireplumber.enable = true;
  };
}
