{ config, pkgs, lib, inputs, stable, ... }:

{
  specialisation.niri.configuration = {
    system.nixos.tags = [ "niri" ];

    imports = [
      ./ironbar.nix
    ];

    programs.niri = {
      enable = true;
      package = pkgs.niri;
    };

    # Lightweight companion tools for this specialisation only
    environment.systemPackages = with pkgs; [
      foot               # Lightweight Wayland terminal
      fuzzel             # Lightweight app launcher
      waybar             # Minimal status bar
      swaylock           # Screen locker
      swayidle           # Idle daemon (turns off OLED panel)
      brightnessctl      # Backlight control
      xwayland-satellite # Needed if you run any X11 apps under niri

      #plasma-integration # Theme compat plugin
    ];

    # Wayland/screen-sharing portals scoped to niri
    xdg.portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gnome
        xdg-desktop-portal-gtk
      ];
      config.niri = {
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
      };
    };

    # Handy session variables for Electron / Wayland apps
    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };

    # Optional: auto-tune power for battery efficiency in this specialisation
    services.power-profiles-daemon.enable = true;

    services.greetd = {
      enable = true;
      settings.default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-user-session --cmd niri-session";
        user = "greeter";
      };
    };
    # Optional: if you use greetd/tuigreet or similar, point it at niri-session
    # (Skip if you already pick sessions from a DM like SDDM/GDM)
    # services.greetd = {
    #   enable = true;
    #   settings.default_session.command = "${pkgs.niri}/bin/niri-session";
    # };
    home-manager.users.hayden = {
      programs.niri.settings = {
        # ---------------------------------------------------------------------------
        # Output (Galaxy Book 3 Pro OLED)
        # ---------------------------------------------------------------------------
        # Run `niri msg outputs` to confirm your exact connector name (usually eDP-1)
        outputs."eDP-1" = {
          mode = {
            width = 2880;
            height = 1800;
            refresh = 120.0; # Drop to 60.0 on your battery specialisation
          };
          scale = 1.75; # Try 1.5 if you want more screen space
          transform.rotation = 0;
          position = {
            x = 0;
            y = 0;
          };
        };

        # ---------------------------------------------------------------------------
        # Input
        # ---------------------------------------------------------------------------
        input = {
          keyboard = {
            xkb = {
              # Adjust if you use "de"
              layout = "us";
            };
            repeat-delay = 250;
            repeat-rate = 35;
          };

          touchpad = {
            tap = true;
            natural-scroll = true;
            dwt = true; # disable-while-typing
            accel-speed = 0.2;
          };

          focus-follows-mouse = {
            enable = true;
            max-scroll-amount = "0%";
          };
        };

        # ---------------------------------------------------------------------------
        # OLED & Battery-Friendly Layout
        # ---------------------------------------------------------------------------
        layout = {
          gaps = 6;
          center-focused-column = "never";

          # True black background for OLED
          background-color = "#000000";

          preset-column-widths = [
            { proportion = 0.33333; }
            { proportion = 0.5; }
            { proportion = 0.66667; }
            { proportion = 1.0; }
          ];
          default-column-width = {
            proportion = 0.5;
          };

          focus-ring = {
            enable = true;
            width = 1;
            # Muted dark gray-blue so static edges don't wear OLED subpixels
            active.color = "#4b5563";
            inactive.color = "#111111";
          };

          border.enable = false;
          shadow.enable = false;
        };

        # ---------------------------------------------------------------------------
        # Misc / Animations (Keep minimal for battery)
        # ---------------------------------------------------------------------------
        prefer-no-csd = true;

        hotkey-overlay.skip-at-startup = true;

        animations = {
          # Set enable = false for max battery efficiency
          enable = true;
          slowdown = 0.8;
        };

        # ---------------------------------------------------------------------------
        # Autostart (Keep it lean)
        # ---------------------------------------------------------------------------
        spawn-at-startup = [
          { command = [ "ironbar" ]; }
          {
            command = [
              "swayidle" "-w"
              "timeout" "180" "niri msg action power-off-monitors"
              "timeout" "300" "swaylock -f -c 000000"
              "before-sleep" "swaylock -f -c 000000"
            ];
          }
        ];

        # ---------------------------------------------------------------------------
        # Window Rules (Avoid burn-in on static bars/apps)
        # ---------------------------------------------------------------------------
        window-rules = [
          {
            matches = [ { app-id = ".*"; } ];
            draw-border-with-background = false;
          }
        ];

        # ---------------------------------------------------------------------------
        # Keybinds (Minimal essential set)
        # ---------------------------------------------------------------------------
        binds = {
          "Mod+Return".action.spawn = "foot"; # Super lightweight Wayland terminal
          "Mod+D".action.spawn = "fuzzel";    # Super lightweight app launcher
          "Mod+Q".action.close-window = [ ];
          "Mod+Shift+E".action.quit = [ ];

          # Focus
          "Mod+H".action.focus-column-left = [ ];
          "Mod+L".action.focus-column-right = [ ];
          "Mod+J".action.focus-window-down = [ ];
          "Mod+K".action.focus-window-up = [ ];

          # Move
          "Mod+Shift+H".action.move-column-left = [ ];
          "Mod+Shift+L".action.move-column-right = [ ];
          "Mod+Shift+J".action.move-window-down = [ ];
          "Mod+Shift+K".action.move-window-up = [ ];

          # Sizing
          "Mod+R".action.switch-preset-column-width = [ ];
          "Mod+F".action.maximize-column = [ ];
          "Mod+Shift+F".action.fullscreen-window = [ ];

          # Workspaces
          "Mod+1".action.focus-workspace = 1;
          "Mod+2".action.focus-workspace = 2;
          "Mod+3".action.focus-workspace = 3;
          "Mod+4".action.focus-workspace = 4;
          "Mod+Shift+1".action.move-column-to-workspace = 1;
          "Mod+Shift+2".action.move-column-to-workspace = 2;
          "Mod+Shift+3".action.move-column-to-workspace = 3;
          "Mod+Shift+4".action.move-column-to-workspace = 4;

          # Brightness & Audio
          "XF86MonBrightnessUp" = {
            allow-when-locked = true;
            action.spawn = [ "brightnessctl" "set" "+5%" ];
          };
          "XF86MonBrightnessDown" = {
            allow-when-locked = true;
            action.spawn = [ "brightnessctl" "set" "5%-" ];
          };
          "XF86AudioRaiseVolume" = {
            allow-when-locked = true;
            action.spawn = [ "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%+" ];
          };
          "XF86AudioLowerVolume" = {
            allow-when-locked = true;
            action.spawn = [ "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-" ];
          };
          "XF86AudioMute" = {
            allow-when-locked = true;
            action.spawn = [ "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle" ];
          };

          # Screenshots
          "Print".action.screenshot = [ ];
          "Mod+Shift+S".action.screenshot-screen = [ ];
        };
      };
    };
  };
}
