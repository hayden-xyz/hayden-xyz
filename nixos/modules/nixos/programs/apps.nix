{ config, pkgs, inputs, stable, ... }:

{
  programs = {
    firefox = {
      enable = true;
    };
    java = {
      enable = true;
      package = pkgs.jdk;
    };
  };
  environment.systemPackages =
    let
      system = pkgs.stdenv.hostPlatform.system;
      tidaLuna = inputs.tidaLuna.packages.${system}.default;

      guiApps = with pkgs; [
        # Browsers
        #brave

        # Communication
        element-desktop
        signal-desktop
        kdePackages.kmail
        kdePackages.kmailtransport
        kdePackages.kmail-account-wizard

        # Music & Video
        tidaLuna

        # Development
        kdePackages.kate
        stable.eclipses.eclipse-java

        # Utilities
        simple-scan
        ausweisapp
      ];
      # :3
      cliTools = with pkgs; [
        # System info & monitoring
        fastfetch
        hyfetch
        btop
        memtest_vulkan
        s-tui

        # Shell & Terminal eye-candy
        cava
        pipes-rs
        oh-my-posh

        # Development
        antigravity-cli

        # Core Utilities & Editors
        wget
        unzip
        unrar
        fzf
        usbutils
        pciutils
        tree
        git
        micro-full
        scrcpy

        # LSPs
        nixd
        nil
      ];
    in
    guiApps ++ cliTools;
}
# ha, you found me ;)
