# desktop/niri_custom.nix
{
  config,
  pkgs,
  inputs,
  ...
}: {
  home.sessionVariables = {
    _JAVA_AWT_WM_NONREPARENTING = "1";
  };

  #swayidle para idle management (apagar monitores en x tiempo)
  services.swayidle.enable = true;

  programs.niri = {
    enable = true;
    # package = pkgs.niri-stable;
    # De tener problemas al hacer test cambiar "Package" por esto
    package = inputs.niri-flake.packages.${pkgs.system}.niri-stable;
    # package = inputs.niri-flake.packages.${pkgs.system}.niri-stable.overrideAttrs (oldAttrs: {
    #   doCheck = false; # ← Deshabilitar tests que fallan
    # });

    settings = {
      environment = {
        DISPLAY = ":0";
        XCURSOR_THEME = "Bibata-Modern-Classic";
        XCURSOR_SIZE = "24";
      };
      cursor = {
        theme = "Bibata-Modern-Classic";
        size = 24;
        hide-when-typing = true;
      };

      workspaces = {
        "up" = {
          open-on-output = "DP-1";
        };
        "main" = {
          open-on-output = "DP-1";
        };
        "down" = {
          open-on-output = "DP-1";
        };

        "up-left" = {
          open-on-output = "DP-3";
        };
        "main-left" = {
          open-on-output = "DP-3";
        };

        "up-right" = {
          open-on-output = "HDMI-A-1";
        };
        "main-right" = {
          open-on-output = "HDMI-A-1";
        };
      };

      outputs = {
        "DP-3" = {
          position = {
            x = 0;
            y = -500;
          };
          transform.rotation = 90;

          mode = {
            width = 2560;
            height = 1080;
            refresh = 99.943;
          };
        };

        "DP-1" = {
          position = {
            x = 1080;
            y = 0;
          };
          focus-at-startup = true;
          scale = 1.1;
          mode = {
            width = 2560;
            height = 1440;
            refresh = 179.999;
          };
        };
        "HDMI-A-1" = {
          position = {
            x = 3408;
            y = 0;
          };
          transform.rotation = 270;
          mode = {
            width = 1920;
            height = 1080;
          };
        };
      };

      layout = {
        background-color = "transparent";
        gaps = 4;
        focus-ring = {
          width = 1.6;
          active.color = "#59BD5E";
        };

        tab-indicator = {
          # Esquinas redondeadas
          corner-radius = 4;

          position = "top";
          # Colores
          active.color = "#3D00FF";
          inactive.color = "#505050";
          urgent.color = "#9b0000";

          gap = 2;
        };
      };
      # Lanzar Noctalia al inicio:
      spawn-at-startup = [
        # {command = ["noctalia"];}
        {command = ["waybar"];}
        {command = ["swaync"];}
        {command = ["wl-paste" "--type" "text" "--watch" "cliphist" "store"];}
        {command = ["wl-paste" "--type" "image" "--watch" "cliphist" "store"];}
        # commando para apagar monirtores en 10 minutos
        {command = ["swayidle" "-w" "timeout" "600" "niri msg action power-off-monitors" "resume" "niri msg action power-on-monitors"];}
        {command = ["sh" "-c" "rm /tmp/noctalia-bar-mode"];}
        {command = ["sh" "-c" "sleep 0.5 && niri msg action focus-workspace main"];}
        {command = ["sh" "-c" "awww-daemon"];}
        {command = ["sh" "-c" "sleep 0.5 && 
                    awww img ~/mi_niri_flake/pkgs/desktop/wallpaper/997820.jpg -o 'HDMI-A-1' &&
                    awww img ~/mi_niri_flake/pkgs/desktop/wallpaper/997820.jpg -o 'DP-3' &&
                    awww img ~/mi_niri_flake/pkgs/desktop/wallpaper/1363695.png -o 'DP-1'"];}
        {command = ["sh" "-c" "sleep 10 && fcitx5 -r"];}
        # {
        #   command = [
        #     "xwayland-satellite"
        #     ":0"
        #   ];
        # }
      ];

      # Configuración básica
      prefer-no-csd = true;

      # Input
      input = {
        focus-follows-mouse.enable = false;
        keyboard.xkb = {
          layout = "us,es";
          variant = ",,";
          options = "grp:win_space_toggle";
        };
        mouse = {
          accel-speed = -0.2;
          accel-profile = "flat";
        };
      };

      # Layout
      # layout = {
      #   gaps = 8;
      #   center-focused-column = "on-overflow";
      #   preset-column-widths = [
      #     { proportion = 0.33333; }
      #     { proportion = 0.5; }
      #     { proportion = 0.66667; }
      #   ];
      # };

      # Keybindings
      binds = with config.lib.niri.actions; {
        # Function keys
        "Mod+F2".action = spawn-sh ''
          mkdir -p /tmp/ocr_t \
            && grim -g "$(slurp)" /tmp/ocr_t/data.png \
            && ocr -p /tmp/ocr_t/data.png | wl-copy
        '';
        "Mod+F3".action = spawn-sh "CONTENT_IMG_N=$(ocr-tr -t es -r) && notify-send Traduccion \"$CONTENT_IMG_N\" && wl-copy \"$CONTENT_IMG_N\"";
        "Mod+F5".action = spawn-sh "wl-paste >> $HOME/Documents/words_to_search.txt && notify-send \"adding to custom words file\"";
        #Multimedia
        "XF86AudioRaiseVolume".action = spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.01+";
        "XF86AudioLowerVolume".action = spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.01-";
        "XF86AudioMute".action = spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle";
        "XF86AudioMicMute".action = spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle";

        "XF86AudioPlay".action = spawn-sh "playerctl play-pause";
        "XF86AudioNext".action = spawn-sh "playerctl next";
        "XF86AudioPrev".action = spawn-sh "playerctl previous";
        "XF86AudioStop".action = spawn-sh "playerctl stop";

        # "Print".action = screenshot;
        "Mod+V".action.spawn = ["kitty" "--class" "clipse" "-e" "clipse"];

        #Reinicia el fcitx5
        "Mod+6".action = spawn-sh "fcitx5 -r";
        #copia y pega en pinyin
        "Mod+8".action = spawn-sh " wtype -M ctrl -k c -m ctrl && wl-paste | pinyin | wl-copy && wtype -M ctrl -k v -m ctrl";
        # el ultimo registro del clipboard se conviertre y se pega en pinyin
        "Mod+0".action = spawn-sh "wl-paste | pinyin | wl-copy && wtype -M ctrl -k v -m ctrl";
        #copia y convierte en pinyin
        "Mod+Y".action = spawn-sh "wtype -M ctrl -k c -m ctrl && wl-paste | pinyin | wl-copy";

        #obtiene el pinyin
        "Mod+apostrophe".action.spawn = [
          "sh"
          "-c"
          "wl-paste | pinyin | wl-copy"
        ];

        "Mod+Print".action.spawn = [
          "sh"
          "-c"
          "FILE=~/Pictures/ScreenShots/$(date +%Y%m%d_%H%M%S)_fd.png &&
          grim - | tee \"$FILE\" | wl-copy &&
              notify-send screenshot copied"
        ];

        "Print".action.spawn = [
          "sh"
          "-c"
          "
          CHUNCK_P=$(slurp) &&
            FILE=~/Pictures/ScreenShots/$(date +%Y%m%d_%H%M%S).png && grim -g \"$CHUNCK_P\" $FILE && 
              wl-copy < $FILE &&
                grim -g \"$CHUNCK_P\" - |
                  wl-copy && notify-send screenshot copied!"
        ];

        "Mod+Escape".action.spawn = ["sh" "-c" "noctalia msg bar-toggle"];
        "Alt+Escape".action.spawn = ["sh" "-c" "noctalia msg panel-toggle control-center"];

        # Aplicaciones
        "Mod+Shift+T".action = spawn-sh "warp-terminal";
        "Mod+Shift+Tab".action = spawn-sh "alacritty";
        "Mod+T".action = spawn "kitty";
        "Mod+Shift+D".action = spawn "fuzzel";
        "Mod+D".action = spawn-sh "kitty -e yazi";
        "Mod+Tab".action = open-overview;
        "Mod+Semicolon".action = spawn-sh "rofi -show window";
        "Mod+P".action = spawn-sh "rofi -show drun";

        #Mostrar hotkeys
        "Mod+Shift+Slash".action = show-hotkey-overlay;

        # Ventanas
        "Mod+Q".action = close-window;
        # "Mod+F".action = fullscreen-window;
        # "Mod+M".action = maximize-column;
        "Mod+BracketLeft".action = consume-or-expel-window-left;
        "Mod+BracketRight".action = consume-or-expel-window-right;
        "Mod+Ctrl+B".action = expel-window-from-column;

        # Navegación
        "Mod+WheelScrollDown".action = focus-column-right;
        "Mod+WheelScrollUp".action = focus-column-left;

        "Mod+Shift+WheelScrollDown".action = focus-workspace-down;
        "Mod+Shift+WheelScrollUp".action = focus-workspace-up;

        "Mod+Left".action = focus-column-left;
        "Mod+Down".action = focus-window-down;
        "Mod+Up".action = focus-window-up;
        "Mod+Right".action = focus-column-right;
        "Mod+H".action = focus-column-left;
        "Mod+J".action = focus-window-down;
        "Mod+K".action = focus-window-up;
        "Mod+L".action = focus-column-right;

        "Mod+Shift+Left".action = move-column-left;
        "Mod+Shift+Down".action = move-window-down;
        "Mod+Shift+Up".action = move-window-up;
        "Mod+Shift+Right".action = move-column-right;
        "Mod+Shift+H".action = move-column-left;
        "Mod+Shift+J".action = move-window-down;
        "Mod+Shift+K".action = move-window-up;
        "Mod+Shift+L".action = move-column-right;

        # Mover ventanas
        "Mod+Ctrl+H".action = move-column-to-monitor-left;
        "Mod+Ctrl+L".action = move-column-to-monitor-right;
        "Mod+Ctrl+Down".action = move-window-down-or-to-workspace-down;
        "Mod+Ctrl+Up".action = move-window-up-or-to-workspace-up;

        # workspaces
        "Mod+1".action.focus-workspace = "main-left";
        "Mod+2".action.focus-workspace = "main";
        "Mod+3".action.focus-workspace = "main-right";
        "Mod+4".action.focus-workspace = "up";
        "Mod+5".action.focus-workspace = "down";

        # "Alt+1".action.focus-workspace = "main";
        # "Alt+2".action.focus-workspace = "main-left";
        "Mod+Shift+1".action.move-column-to-workspace = "main-left";
        "Mod+Shift+2".action.move-column-to-workspace = "main";
        "Mod+Shift+3".action.move-column-to-workspace = "main-right";
        "Mod+Shift+4".action.move-column-to-workspace = "up";
        "Mod+Shift+5".action.move-column-to-workspace = "down";

        "Mod+Alt+1".action.move-column-to-workspace = "main";
        "Mod+Alt+2".action.move-column-to-workspace = "main-left";
        "Mod+Alt+3".action.move-column-to-workspace = "up";
        "Mod+Alt+4".action.move-column-to-workspace = "up-left";

        # "Mod+6".action = spawn-sh "discordpbt";
        # "Mod+7".action = spawn-sh "steam";
        # "Mod+8".action = spawn-sh "obs";

        "Mod+Ctrl+1".action = spawn-sh "kitty -e zellij";
        "Mod+Ctrl+2".action = spawn-sh "kitty -e lazygit";
        "Mod+Ctrl+3".action = spawn-sh "kitty -e nvim";
        "Mod+Ctrl+4".action = spawn-sh "code";

        #Monitores
        "Mod+Alt+H".action = focus-monitor-left;
        "Mod+Alt+Left".action = focus-monitor-left;
        "Mod+Alt+L".action = focus-monitor-right;
        "Mod+Alt+Right".action = focus-monitor-right;

        "Mod+Ctrl+Left".action = move-column-to-monitor-left;
        "Mod+Ctrl+Right".action = move-column-to-monitor-right;

        # "Mod+Ctrl+Down".action = move-column-to-monitor-down;
        # "Mod+Ctrl+Up".action = move-column-to-monitor-up;

        # "Mod+Shift+Ctrl+L".action = move-column-to-monitor-right;
        # "Mod+Shift+Ctrl+H".action = move-column-to-monitor-left;

        # Mover a workspace
        "Mod+Shift+Ctrl+J".action = move-column-to-workspace-down;
        "Mod+Shift+Ctrl+K".action = move-column-to-workspace-up;

        "Mod+Page_Down".action = focus-workspace-down;
        "Mod+Page_Up".action = focus-workspace-up;
        "Mod+U".action = focus-workspace-down;
        "Mod+I".action = focus-workspace-up;

        "Mod+Shift+Page_Down".action = move-column-to-workspace-down;
        "Mod+Shift+Page_Up".action = move-column-to-workspace-up;
        "Mod+Shift+U".action = move-column-to-workspace-down;
        "Mod+Shift+I".action = move-column-to-workspace-up;

        "Mod+Ctrl+Page_Down".action = move-workspace-down;
        "Mod+Ctrl+Page_Up".action = move-workspace-up;
        "Mod+Ctrl+U".action = move-workspace-down;
        "Mod+Ctrl+I".action = move-workspace-up;

        # expel
        "Mod+Comma".action = consume-window-into-column;
        "Mod+Period".action = expel-window-from-column;
        "Mod+R".action = switch-preset-column-width;

        "Mod+Shift+R".action = switch-preset-window-height;
        "Mod+Ctrl+R".action = reset-window-height;
        "Mod+F".action = maximize-column;
        "Mod+Alt+F".action = fullscreen-window;

        #Expand focused column
        "Mod+Ctrl+F".action = expand-column-to-available-width;
        "Mod+Shift+F".action.set-window-height = "100%";

        "Mod+C".action = center-column;
        "Mod+Ctrl+C".action = center-visible-columns;

        "Mod+Minus".action.set-column-width = "-10%";
        "Mod+Equal".action.set-column-width = "+10%";
        "Mod+Ctrl+Equal".action.set-column-width = "+1%";
        "Mod+Ctrl+Minus".action.set-column-width = "-1%";

        "Mod+Shift+Minus".action.set-window-height = "-10%";
        "Mod+Shift+Equal".action.set-window-height = "+10%";

        #Move the focused window between the floating and the tiling layout.
        "Mod+Alt+V".action = toggle-window-floating;
        "Mod+Shift+V".action = switch-focus-between-floating-and-tiling;

        # Toggle tabbed column display mode.
        # Windows in this column will appear as vertical tabs,
        # rather than stacked on top of each other.
        "Mod+W".action = toggle-column-tabbed-display;

        # ERROR
        # "Print".action = screenshot;
        # "Ctrl+Print".action = screenshot-screen;
        # "Alt+Print".action = screenshot-window;

        "Ctrl+Alt+Delete".action = quit;

        # Powers off the monitors. To turn them back on, do any input like
        # moving the mouse or pressing any other key.
        "Mod+Shift+P".action = power-off-monitors;

        # Sistema
        "Mod+Shift+E".action = quit;
        # "Mod+Shift+R".action = spawn "sh" "-c" "niri msg action quit; niri";

        #  Finer height adjustments when in column with other windows.
      };
      layer-rules = [
        {
          matches = [
            {
              namespace = "^linux-wallpaperengine$";
            }
            {
              namespace = "^awww-daemon$";
            }
            {
              namespace = "^mpvpaper$";
            }
          ];
          place-within-backdrop = true;
        }
      ];
      overview = {
        workspace-shadow.enable = false;
      };

      # Ventanas flotantes
      window-rules = [
        {
          geometry-corner-radius = {
            bottom-left = 5.0;
            bottom-right = 5.0;
            top-left = 5.0;
            top-right = 5.0;
          };
          clip-to-geometry = true;
        }
        {
          matches = [{app-id = "^clipse$";}];
          open-floating = true;
          default-column-width = {fixed = 600;};
          default-window-height = {fixed = 300;};
          default-floating-position = {
            x = 16;
            y = 16;
            relative-to = "bottom-left";
          };
        }

        {
          matches = [
            {app-id = "^jetbrains-.*";}
          ];
          # Puedes agregar reglas específicas aquí si es necesario
        }
      ];

      debug = {
        honor-xdg-activation-with-invalid-serial = {};
      };

      # debug.honor-xdg-activation-with-invalid-serial = true;
    };
  };
}
