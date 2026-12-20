{ config, pkgs, lib, inputs, stable, ... }:

{
  home-manager.users.hayden = {
    home.packages = with pkgs; [
      ironbar
    ];

    # Minimal, battery-friendly Ironbar layout (no seconds in clock)
    xdg.configFile."ironbar/config.json".text = builtins.toJSON {
      position = "top";
      height = 28;
      anchor_to_edges = true;

      start = [
        {
          type = "workspaces";
          all_monitors = false;
        }
      ];

      center = [
        {
          type = "focused";
          show_icon = false;
          show_title = true;
          truncate = {
            mode = "end";
            length = 50;
          };
        }
      ];

      end = [
        {
          type = "tray";
          icon_size = 16;
        }
        {
          type = "volume";
          format = "vol {percentage}%";
          max_volume = 100;
        }
        {
          type = "battery";
          format = "{percentage}%";
          show_if = "charging|discharging|full";
        }
        {
          type = "clock";
          format = "%a %b %d  %H:%M";
        }
        {
          type = "custom";
          name = "power-menu";
          bar = [
            {
              type = "button";
              name = "power-btn";
              label = "⏻";
              on_click = "popup:toggle";
            }
          ];
          popup = [
            {
              type = "box";
              orientation = "vertical";
              widgets = [
                {
                  type = "button";
                  label = "Lock";
                  on_click = "!swaylock -f -c 000000";
                }
                {
                  type = "button";
                  label = "Suspend";
                  on_click = "!systemctl suspend";
                }
                {
                  type = "button";
                  label = "Log out";
                  on_click = "!niri msg action quit --skip-confirmation";
                }
                {
                  type = "button";
                  label = "Reboot";
                  on_click = "!systemctl reboot";
                }
                {
                  type = "button";
                  label = "Power off";
                  on_click = "!systemctl poweroff";
                }
              ];
            }
          ];
        }
      ];
    };

    # True-black OLED theme with muted text to reduce burn-in risk
    xdg.configFile."ironbar/style.css".text = ''
      * {
        font-family: "Inter", "JetBrainsMono Nerd Font", sans-serif;
        font-size: 12px;
        border: none;
        border-radius: 0;
        box-shadow: none;
      }

      .background {
        background-color: #000000;
        color: #9ca3af;
      }

      #bar {
        background-color: #000000;
        border-bottom: 1px solid #111111;
      }

      .workspaces .item {
        padding: 0 8px;
        color: #4b5563;
        background-color: transparent;
      }

      .workspaces .item.focused {
        color: #d1d5db;
        border-bottom: 1px solid #4b5563;
      }

      .workspaces .item:hover {
        color: #e5e7eb;
        background-color: #111111;
      }

      .focused {
        color: #6b7280;
        padding: 0 12px;
      }

      .tray,
      .volume,
      .battery,
      .clock {
        padding: 0 10px;
        color: #9ca3af;
      }

      .clock {
        color: #d1d5db;
        font-weight: 500;
      }

      .popup {
        background-color: #0a0a0a;
        border: 1px solid #1f2937;
        color: #d1d5db;
        padding: 6px;
      }
      .power-btn {
        padding: 0 12px;
        color: #6b7280;
        background-color: transparent;
      }

      .power-btn:hover {
        color: #e5e7eb;
        background-color: #111111;
      }

      .popup-power-menu button {
        padding: 6px 16px;
        color: #9ca3af;
        background-color: transparent;
        min-width: 110px;
      }

      .popup-power-menu button:hover {
        color: #e5e7eb;
        background-color: #1f2937;
      }
    '';
  };
}
