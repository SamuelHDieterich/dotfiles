{
  flake.homeModules.noctalia =
    { config, lib, ... }:
    let
      # The option only exists when the mango module is imported
      useMango = config.wayland.windowManager.mango.enable or false;
    in
    {
      programs.noctalia.settings = {
        # Bar: quiet by default, details on hover
        bar.default = {
          start = [ "workspaces" ] ++ lib.optional useMango "mango_layout";
          center = [ "group:stats" ];
          end = [
            "media"
            "group:controls"
            "group:extras"
            "notifications"
            "battery"
            "clock"
            "caffeine"
            "session"
          ];
          margin_ends = 0;
          radius_top_left = 0;
          radius_top_right = 0;
          widget_spacing = 10;
          dead_zone.actions.middle = "annotate";

          capsule_group = [
            # System stats in one capsule; values turn red only past the activity thresholds
            {
              id = "stats";
              members = [
                "cpu"
                "temp"
                "gpu"
                "ram"
                "network_rx"
                "network_tx"
              ];
            }
            # Levels show on the OSD when they change, so the bar keeps only the icons
            {
              id = "controls";
              members = [
                "input_volume"
                "volume"
                "brightness"
                "bluetooth"
              ];
            }
            # Rarely glanced at: collapsed to the tray until hovered, unfolding away from the clock
            {
              id = "extras";
              members = [
                "tray"
                "bar"
                "bar_2"
                "clipboard"
              ];
              accordion = true;
              accordion_direction = "start";
            }
          ];
        };
        widget = {
          cpu = {
            type = "sysmon";
            stat = "cpu_usage";
            visualization = "none";
          };
          # The CPU package sensor, the hottest point of the die
          temp = {
            type = "sysmon";
            stat = "cpu_temp";
            visualization = "none";
            glyph = "temperature";
          };
          # NVIDIA while it is awake (it drives the HDMI monitor), the Intel iGPU while it sleeps
          gpu = {
            type = "sysmon";
            stat = "gpu_usage";
            visualization = "none";
          };
          ram = {
            type = "sysmon";
            stat = "ram_used";
            visualization = "none";
          };
          # A fixed width stops changing speeds from shifting the whole centre lane
          network_rx = {
            type = "sysmon";
            stat = "net_rx";
            visualization = "none";
            network_speed_compact = true;
            label_min_width = 40.0;
          };
          network_tx = {
            type = "sysmon";
            stat = "net_tx";
            visualization = "none";
            network_speed_compact = true;
            label_min_width = 40.0;
          };
          input_volume = {
            type = "volume";
            device = "input";
            peek = true;
          };
          # Round artwork on its own, title and artist slide out on hover; track changes already show on the OSD
          media = {
            peek = true;
            circular_album_art = true;
            hide_when_no_media = true;
            title_scroll = "on_hover";
          };
          volume.peek = true;
          brightness.peek = true;
          bluetooth.peek = true;

          bar.type = "icefish/phone-connect:bar";
          bar_2.type = "lfdominguez/claude-sessions:bar";
          workspaces.style = "minimal";
        }
        // lib.optionalAttrs useMango {
          # Layout of the focused monitor, on every bar
          mango_layout = {
            type = "ezequiel/mango_layouts:btn";
            show_text = true;
          };
        };
      };
    };
}
