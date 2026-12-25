{
  # Replaces waybar + dunst + wbg: bar, notifications, launcher, OSDs and wallpaper in one shell
  flake.homeModules.noctalia =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # The option only exists when the mango module is imported
      useMango = config.wayland.windowManager.mango.enable or false;
    in
    {
      programs.noctalia = {
        enable = true;
        systemd.enable = true;
        settings = {
          # The wallpaper stays fixed, so transitions never run
          wallpaper.default.path = "${config.home.homeDirectory}/Pictures/Wallpaper/wallpaper";
          # Brightness for external monitors over DDC/CI; the host must enable hardware.i2c
          brightness.enable_ddcutil = true;

          shell = {
            font_family = "JetBrainsMono Nerd Font Mono";
            polkit_agent = true;
            screen_time_enabled = true;
            show_close_buttons = false;
            screenshot = {
              annotate = true;
              remember_last_region = true;
            };
            # Noctalia has no command runner, so /run lists PATH and runs the pick or typed text through a login shell
            launcher.dmenu.entry.run = {
              label = "Run";
              prefix = "run";
              glyph = "terminal";
              freeform = true;
              command = ''IFS=:; for dir in $PATH; do ls "$dir" 2>/dev/null; done | sort -u'';
              exec = "sh -lc {selection}";
            };
          };

          theme = {
            source = "wallpaper";
            wallpaper_scheme = "m3-rainbow";
            mode = "dark";
            pure_black_dark = true;
          };

          plugins.enabled = [
            "noctalia/notes"
            "icefish/phone-connect"
            "lfdominguez/claude-sessions"
          ]
          ++ lib.optional useMango "ezequiel/mango_layouts";
          plugin_settings."icefish/phone-connect".battery_display = "hidden";
          # The plugin finds accounts with `pgrep -x claude`, which misses the Nix-wrapped binary (its process is named .claude-unwrapped), so list them up front
          plugin_settings."lfdominguez/claude-sessions".config_dirs = lib.mapAttrsToList (
            _: account: account.configDir
          ) (config.claudeCode.accounts or { });

          # Panels and surfaces
          control_center = {
            width = 1000;
            calendar.show_events_location = true;
          };
          osd.follow_focused_output = true;
          lockscreen.transition = [ "zoom" ];
          hot_corners = {
            enabled = true;
            bottom_right = {
              action = "command";
              command = "noctalia msg panel-toggle noctalia/notes:panel";
            };
          };
          # Services
          battery.warning_threshold = 25;
          bluetooth = {
            connect_when_enabled = true;
            connection_notifications = true;
          };
          calendar = {
            enabled = true;
            dedupe_events = true;
            refresh_minutes = 5;
          };
          location.auto_locate = true;

          # Idle: lock at 10 min, screen off at 11, suspend at 15
          idle = {
            behavior_order = [
              "lock"
              "screen-off"
              "lock-and-suspend"
            ];
            behavior = {
              lock = {
                action = "lock";
                enabled = true;
                timeout = 600.0;
              };
              screen-off = {
                action = "screen_off";
                enabled = true;
                timeout = 660.0;
              };
              lock-and-suspend = {
                action = "lock_and_suspend";
                enabled = true;
                timeout = 900.0;
              };
            };
          };
        };
      };

      # Looked up on PATH by noctalia
      home.packages = with pkgs; [
        ddcutil # DDC/CI monitor control
      ];
    };
}
