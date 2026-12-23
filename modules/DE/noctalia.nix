_: {
  flake.nixosModules = {
    noctalia = {pkgs, ...}: {
      networking.networkmanager.enable = true;
      hardware.bluetooth.enable = true;
      services.power-profiles-daemon.enable = false;
      services.upower.enable = true;
      programs.noctalia.enable = true;

      # Changes made in Noctalia's own settings window are saved to
      # ~/.local/state/noctalia/settings.toml and win over these. Run
      # `noctalia config export` to see them all when copying them back here.
      # The weather location is private: ~/.config/noctalia/location.toml
      my.home = {config, ...}: {
        programs.noctalia = {
          enable = true;
          package = pkgs.noctalia;
          settings = {
            audio = {
              enable_overdrive = true;
              enable_sounds = true;
            };
            bar = {
              widgets = {
                border = "primary";
                border_width = 0.5;
                center = ["wallpaper" "control-center" "notifications"];
                end = ["tray" "clipboard" "network" "bluetooth" "input_volume" "volume" "brightness" "battery" "clock" "session"];
                font_family = "Hack Nerd Font";
                margin_ends = 10;
                reserve_space = false;
                smart_auto_hide = true;
                start = ["workspaces"];
                thickness = 41;
                dead_zone = {
                  actions = {
                    middle = "panel-toggle control-center media";
                    scroll_right = "desktop-widgets-toggle";
                  };
                };
              };
            };
            control_center = {
              shortcuts = [
                {type = "caffeine";}
                {type = "nightlight";}
                {type = "notification";}
                {type = "clipboard";}
                {type = "keyboard_layout";}
                {type = "mic_mute";}
              ];
            };
            dock = {
              active_monitor_only = true;
              auto_hide = true;
              reserve_space = false;
              show_dots = true;
              show_instance_count = false;
            };
            idle = {
              behavior_order = ["lock" "screen-off" "lock-and-suspend"];
              pre_action_fade_seconds = 10;
              behavior = {
                lock = {
                  action = "lock";
                  enabled = false;
                  timeout = 600.0;
                };
                lock-and-suspend = {
                  action = "lock_and_suspend";
                  enabled = false;
                  timeout = 900.0;
                };
                screen-off = {
                  action = "screen_off";
                  enabled = true;
                  timeout = 600.0;
                };
              };
            };
            lockscreen = {fingerprint = false;};
            nightlight = {enabled = true;};
            shell = {
              niri_overview_type_to_launch_enabled = true;
              password_style = "random";
              panel = {
                launcher_placement = "attached";
                launcher_position = "top_center";
                open_near_click_session = true;
                session_position = "center";
              };
              session = {
                actions = [
                  {
                    action = "lock";
                    countdown_seconds = 0.0;
                    enabled = true;
                    shortcut = "1";
                    variant = "default";
                  }
                  {
                    action = "logout";
                    countdown_seconds = 0.0;
                    enabled = false;
                    shortcut = "2";
                    variant = "default";
                  }
                  {
                    action = "lock_and_suspend";
                    countdown_seconds = 0.0;
                    enabled = false;
                    shortcut = "3";
                    variant = "default";
                  }
                  {
                    action = "reboot";
                    countdown_seconds = 0.0;
                    enabled = true;
                    shortcut = "4";
                    variant = "default";
                  }
                  {
                    action = "shutdown";
                    countdown_seconds = 0.0;
                    enabled = true;
                    shortcut = "5";
                    variant = "destructive";
                  }
                ];
              };
            };
            system = {
              monitor = {
                cpu_poll_seconds = 5;
                memory_poll_seconds = 5;
                network_poll_seconds = 5;
              };
            };
            theme = {
              builtin = "Catppuccin";
              mode = "dark";
              source = "builtin";
              wallpaper_scheme = "m3-content";
              # theme.nix handles GTK and Qt
              templates = {builtin_ids = [];};
            };
            wallpaper = {
              directory = "${config.home.homeDirectory}/Pictures/Wallpapers";
              default = {path = "/repos/NixOS-KodNovaOS/wallpaper.png";};
            };
            widget = {
              clock = {color = "tertiary";};
              input_volume = {show_label = false;};
              network = {
                show_label = false;
                show_vpn_label = true;
              };
              workspaces = {
                focused_output_only = true;
                hide_when_empty = true;
                occupied_color = "tertiary";
              };
            };
          };
        };
      };
    };

    # Widget positions depend on each machine's monitors
    solModule = _: {
      my.home.programs.noctalia.settings = {
        desktop_widgets = {
          schema_version = 2;
          widget_order = ["desktop-widget-0000000000000001" "desktop-widget-0000000000000002" "desktop-widget-0000000000000003" "desktop-widget-0000000000000004"];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            desktop-widget-0000000000000001 = {
              box_height = 96.0;
              box_width = 208.0;
              cx = 2136.0;
              cy = 256.0;
              output = "DP-2";
              placement_height = 1440.0;
              placement_width = 2560.0;
              rotation = 0.0;
              type = "clock";
              settings = {background = false;};
            };
            desktop-widget-0000000000000002 = {
              box_height = 0.0;
              box_width = 0.0;
              cx = 1280.0;
              cy = 720.0;
              output = "DP-2";
              placement_height = 1440.0;
              placement_width = 2560.0;
              rotation = 0.0;
              type = "fancy_audio_visualizer";
              settings = {
                background = false;
                primary_color = "tertiary";
                secondary_color = "primary";
                visualization_mode = "bars_rings";
              };
            };
            desktop-widget-0000000000000003 = {
              box_height = 96.0;
              box_width = 320.0;
              cx = 352.0;
              cy = 192.0;
              output = "DP-2";
              placement_height = 1440.0;
              placement_width = 2560.0;
              rotation = 0.0;
              type = "audio_visualizer";
              settings = {
                background = false;
                bands = 32;
                color_2 = "tertiary";
                show_when_idle = true;
              };
            };
            desktop-widget-0000000000000004 = {
              box_height = 0.0;
              box_width = 0.0;
              cx = 355.0;
              cy = 310.0;
              output = "DP-2";
              placement_height = 1440.0;
              placement_width = 2560.0;
              rotation = 0.0;
              type = "media_player";
              settings = {hide_when_no_media = true;};
            };
          };
        };
        lockscreen_widgets = {
          enabled = true;
          schema_version = 2;
          widget_order = ["lockscreen-login-box@DP-2" "lockscreen-login-box@DVI-D-1" "lockscreen-login-box@HDMI-A-1" "lockscreen-widget-0000000000000001" "lockscreen-widget-0000000000000002"];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            "lockscreen-login-box@DP-2" = {
              box_height = 196.0;
              box_width = 810.0;
              cx = 1280.0;
              cy = 1258.0;
              output = "DP-2";
              placement_height = 1440.0;
              placement_width = 2560.0;
              rotation = 0.0;
              type = "login_box";
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                center_password_text = false;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_media = true;
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
            "lockscreen-login-box@DVI-D-1" = {
              box_height = 196.0;
              box_width = 810.0;
              cx = 960.0;
              cy = 898.0;
              output = "DVI-D-1";
              placement_height = 1080.0;
              placement_width = 1920.0;
              rotation = 0.0;
              type = "login_box";
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                center_password_text = false;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_media = true;
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
            "lockscreen-login-box@HDMI-A-1" = {
              box_height = 196.0;
              box_width = 810.0;
              cx = 960.0;
              cy = 898.0;
              output = "HDMI-A-1";
              placement_height = 1080.0;
              placement_width = 1920.0;
              rotation = 0.0;
              type = "login_box";
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                center_password_text = false;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_media = true;
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
            lockscreen-widget-0000000000000001 = {
              box_height = 192.0;
              box_width = 352.0;
              cx = 1280.0;
              cy = 448.0;
              output = "DP-2";
              placement_height = 1440.0;
              placement_width = 2560.0;
              rotation = 0.0;
              type = "clock";
              settings = {background = false;};
            };
            lockscreen-widget-0000000000000002 = {
              box_height = 0.0;
              box_width = 0.0;
              cx = 1280.0;
              cy = 720.0;
              output = "DP-2";
              placement_height = 1440.0;
              placement_width = 2560.0;
              rotation = 0.0;
              type = "fancy_audio_visualizer";
              settings = {background = false;};
            };
          };
        };
      };
    };

    lunaModule = _: {
      my.home.programs.noctalia.settings = {
        desktop_widgets = {
          schema_version = 2;
          widget_order = ["desktop-widget-0000000000000001" "desktop-widget-0000000000000002" "desktop-widget-0000000000000003" "desktop-widget-0000000000000004"];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            desktop-widget-0000000000000001 = {
              box_height = 96.0;
              box_width = 208.0;
              cx = 1282.0;
              cy = 154.0;
              output = "eDP-1";
              placement_height = 864.0;
              placement_width = 1536.0;
              rotation = 0.0;
              type = "clock";
              settings = {background = false;};
            };
            desktop-widget-0000000000000002 = {
              box_height = 0.0;
              box_width = 0.0;
              cx = 768.0;
              cy = 432.0;
              output = "eDP-1";
              placement_height = 864.0;
              placement_width = 1536.0;
              rotation = 0.0;
              type = "fancy_audio_visualizer";
              settings = {
                background = false;
                primary_color = "tertiary";
                secondary_color = "primary";
                visualization_mode = "bars_rings";
              };
            };
            desktop-widget-0000000000000003 = {
              box_height = 96.0;
              box_width = 320.0;
              cx = 240.0;
              cy = 115.0;
              output = "eDP-1";
              placement_height = 864.0;
              placement_width = 1536.0;
              rotation = 0.0;
              type = "audio_visualizer";
              settings = {
                background = false;
                bands = 32;
                color_2 = "tertiary";
                show_when_idle = true;
              };
            };
            desktop-widget-0000000000000004 = {
              box_height = 0.0;
              box_width = 0.0;
              cx = 240.0;
              cy = 233.0;
              output = "eDP-1";
              placement_height = 864.0;
              placement_width = 1536.0;
              rotation = 0.0;
              type = "media_player";
              settings = {hide_when_no_media = true;};
            };
          };
        };
        lockscreen_widgets = {
          enabled = true;
          schema_version = 2;
          widget_order = ["lockscreen-login-box@eDP-1" "lockscreen-widget-0000000000000001" "lockscreen-widget-0000000000000002"];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            "lockscreen-login-box@eDP-1" = {
              box_height = 196.0;
              box_width = 810.0;
              cx = 768.0;
              cy = 682.0;
              output = "eDP-1";
              placement_height = 864.0;
              placement_width = 1536.0;
              rotation = 0.0;
              type = "login_box";
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                center_password_text = false;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_media = true;
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
            lockscreen-widget-0000000000000001 = {
              box_height = 192.0;
              box_width = 352.0;
              cx = 768.0;
              cy = 230.0;
              output = "eDP-1";
              placement_height = 864.0;
              placement_width = 1536.0;
              rotation = 0.0;
              type = "clock";
              settings = {background = false;};
            };
            lockscreen-widget-0000000000000002 = {
              box_height = 0.0;
              box_width = 0.0;
              cx = 768.0;
              cy = 432.0;
              output = "eDP-1";
              placement_height = 864.0;
              placement_width = 1536.0;
              rotation = 0.0;
              type = "fancy_audio_visualizer";
              settings = {background = false;};
            };
          };
        };
      };
    };
  };
}
