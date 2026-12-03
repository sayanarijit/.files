{inputs, ...}: {
  config.nixosModules.niri = {
    pkgs,
    lib,
    ...
  }: {
    imports = [
      inputs.niri.nixosModules.niri
    ];

    niri-flake.cache.enable = false;

    programs.niri = {
      enable = true;
      package = pkgs.niri;
    };

    home-manager.users.sayanarijit.programs.niri.settings = {
      input = {
        keyboard = {
          repeat-delay = 200;
          repeat-rate = 50;
        };
        touchpad = {
          tap = true;
          natural-scroll = false;
          accel-profile = "adaptive";
        };
        mouse = {
          accel-profile = "adaptive";
        };
        warp-mouse-to-focus.enable = true;
        touch.enable = false;
      };

      outputs = {
        "eDP-1" = {
          scale = lib.mkDefault 1.0;
          transform = {
            flipped = false;
            rotation = 0;
          };
          position = {
            x = 0;
            y = 1080;
          };
        };

        "HDMI-A-1" = {
          focus-at-startup = true;
          mode = {
            width = 1920;
            height = 1080;
            refresh = 60.0;
          };
          position = {
            x = 0;
            y = 0;
          };
        };
      };

      layout = {
        gaps = 4;
        center-focused-column = "never";

        preset-column-widths = [
          {proportion = 0.33333;}
          {proportion = 0.5;}
          {proportion = 0.66667;}
          {proportion = 1.0;}
        ];

        preset-window-heights = [
          {proportion = 0.33333;}
          {proportion = 0.5;}
          {proportion = 0.66667;}
          {proportion = 1.0;}
        ];

        default-column-width = {proportion = 1.0;};

        focus-ring = {
          enable = true;
          width = 4;
          active.gradient = {
            from = "#80c8ff";
            to = "#bbddff";
            angle = 45;
          };
          inactive.gradient = {
            from = "#505050";
            to = "#808080";
            angle = 45;
            relative-to = "workspace-view";
          };
        };

        border = {
          enable = false;
          width = 4;
          active.color = "#ffc87f";
          inactive.color = "#505050";
        };

        shadow = {
          enable = false;
          softness = 30;
          spread = 5;
          offset = {
            x = 0;
            y = 5;
          };
          color = "#0007";
        };
      };

      environment = {
        DISPLAY = ":0";
        NIXOS_OZONE_WL = "1";
        MOZ_ENABLE_WAYLAND = "1";
        QT_QPA_PLATFORM = "wayland";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        QT_QPA_PLATFORMTHEME = "qt6ct";
        GTK_THEME = "Adwaita:dark";
        WLR_NO_HARDWARE_CURSORS = "1";
      };

      spawn-at-startup = [
        {argv = ["noctalia"];}
      ];

      prefer-no-csd = true;
      screenshot-path = null;

      debug = {
        # Allows notification actions and window activation from Noctalia.
        honor-xdg-activation-with-invalid-serial = [];
      };

      window-rules = [
        {
          matches = [{app-id = "wezterm";}];
          default-column-width = {};
        }
        {
          matches = [
            {
              app-id = "firefox$";
              title = "^Picture-in-Picture$";
            }
            {
              app-id = "^chrome-";
              title = "^Bitwarden$";
            }
          ];
          open-floating = true;
        }
        {
          matches = [
            {app-id = ''^org\.keepassxc\.KeePassXC$'';}
            {app-id = ''^org\.gnome\.World\.Secrets$'';}
            {
              app-id = "^chrome-";
              title = "^Bitwarden$";
            }
          ];
          block-out-from = "screen-capture";
        }
        {
          geometry-corner-radius = {
            top-left = 12.0;
            top-right = 12.0;
            bottom-right = 12.0;
            bottom-left = 12.0;
          };
          clip-to-geometry = true;
        }
      ];

      layer-rules = [
        {
          matches = [{namespace = "^noctalia-overview*";}];
          place-within-backdrop = true;
        }
      ];

      hotkey-overlay.skip-at-startup = true;

      workspaces = {
        "1-browser".open-on-output = "HDMI-A-1";
        "2-editor".open-on-output = "HDMI-A-1";
        "3-services".open-on-output = "HDMI-A-1";
        "4-chat".open-on-output = "HDMI-A-1";
        "5-music".open-on-output = "HDMI-A-1";
        "6".open-on-output = "HDMI-A-1";
        "7".open-on-output = "HDMI-A-1";
        "8".open-on-output = "HDMI-A-1";
        "9".open-on-output = "HDMI-A-1";
        "Z-laptop".open-on-output = "eDP-1";
      };

      binds = {
        "Mod+Shift+Slash".action.show-hotkey-overlay = [];

        "Mod+T".action.spawn = "ghostty";
        "Mod+Shift+T".action.spawn = "alacritty";
        "Alt+Space".action.spawn = ["noctalia" "msg" "panel-toggle" "launcher"];
        "Super+Alt+L".action.spawn = ["noctalia" "msg" "session" "lock-and-suspend"];

        "XF86AudioRaiseVolume" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "volume-up"];
        };
        "Mod+XF86AudioRaiseVolume" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "mic-volume-up"];
        };
        "XF86AudioLowerVolume" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "volume-down"];
        };
        "Mod+XF86AudioLowerVolume" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "mic-volume-down"];
        };
        "XF86AudioMute" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "volume-mute"];
        };
        "Mod+XF86AudioMute" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "mic-mute"];
        };
        "XF86AudioMicMute" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "mic-mute"];
        };
        "XF86MonBrightnessUp" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "brightness-up" "all"];
        };
        "XF86MonBrightnessDown" = {
          allow-when-locked = true;
          action.spawn = ["noctalia" "msg" "brightness-down" "all"];
        };

        "Mod+Q".action.close-window = [];

        "Mod+Left".action.focus-column-left = [];
        "Mod+Down".action.focus-window-down = [];
        "Mod+Up".action.focus-window-up = [];
        "Mod+Right".action.focus-column-right = [];

        "Mod+Shift+Left".action.move-column-left = [];
        "Mod+Shift+Down".action.move-window-down = [];
        "Mod+Shift+Up".action.move-window-up = [];
        "Mod+Shift+Right".action.move-column-right = [];

        "Mod+Page_Down".action.focus-monitor-down = [];
        "Mod+Page_Up".action.focus-monitor-up = [];
        "Mod+Shift+Page_Down".action.move-column-to-monitor-down = [];
        "Mod+Shift+Page_Up".action.move-column-to-monitor-up = [];

        "Mod+0".action.focus-workspace = "Z-laptop";
        "Mod+1".action.focus-workspace = "1-browser";
        "Mod+2".action.focus-workspace = "2-editor";
        "Mod+3".action.focus-workspace = "3-services";
        "Mod+4".action.focus-workspace = "4-chat";
        "Mod+5".action.focus-workspace = "5-music";
        "Mod+6".action.focus-workspace = "6";
        "Mod+7".action.focus-workspace = "7";
        "Mod+8".action.focus-workspace = "8";
        "Mod+9".action.focus-workspace = "9";

        "Mod+Shift+0".action.move-column-to-workspace = "Z-laptop";
        "Mod+Shift+1".action.move-column-to-workspace = "1-browser";
        "Mod+Shift+2".action.move-column-to-workspace = "2-editor";
        "Mod+Shift+3".action.move-column-to-workspace = "3-services";
        "Mod+Shift+4".action.move-column-to-workspace = "4-chat";
        "Mod+Shift+5".action.move-column-to-workspace = "5-music";
        "Mod+Shift+6".action.move-column-to-workspace = "6";
        "Mod+Shift+7".action.move-column-to-workspace = "7";
        "Mod+Shift+8".action.move-column-to-workspace = "8";
        "Mod+Shift+9".action.move-column-to-workspace = "9";

        "Mod+BracketLeft".action.consume-or-expel-window-left = [];
        "Mod+BracketRight".action.consume-or-expel-window-right = [];
        "Mod+Shift+Comma".action.consume-window-into-column = [];
        "Mod+Shift+Period".action.expel-window-from-column = [];

        "Mod+W".action.switch-preset-column-width = [];
        "Mod+H".action.switch-preset-window-height = [];
        "Mod+Shift+H".action.reset-window-height = [];
        "Mod+return".action.maximize-column = [];
        "Mod+F".action.fullscreen-window = [];
        "Mod+Ctrl+F".action.expand-column-to-available-width = [];
        "Mod+C".action.center-column = [];

        "Mod+Minus".action.set-column-width = "-10%";
        "Mod+Equal".action.set-column-width = "+10%";
        "Mod+Shift+Minus".action.set-window-height = "-10%";
        "Mod+Shift+Equal".action.set-window-height = "+10%";

        "Mod+Shift+F".action.toggle-window-floating = [];
        "Mod+V".action.spawn = ["noctalia" "msg" "panel-toggle" "clipboard"];

        "Mod+Space" = {
          repeat = false;
          action.toggle-overview = [];
        };

        "Print".action.screenshot = {show-pointer = false;};
        "Ctrl+Print".action.screenshot-screen = [];
        "Alt+Print".action.screenshot-window = [];
        "Mod+Print".action.spawn-sh = "wf-recorder -a -f ~/Videos/screencast-$(date +%Y%m%d-%H%M%S).mkv";
        "Mod+Shift+Print".action.spawn = ["pkill" "wf-recorder"];
        "Mod+Period".action.spawn = ["noctalia" "msg" "panel-toggle" "launcher" "/emo"];

        "Mod+Escape" = {
          allow-inhibiting = false;
          action.toggle-keyboard-shortcuts-inhibit = [];
        };

        "Ctrl+Alt+Delete".action.quit = [];
        "Mod+Shift+P".action.power-off-monitors = [];
      };
    };
  };
}
