{ inputs, ... }:
{
  flake.homeModules.hyprland =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      screenshot-command =
        mode:
        pkgs.writeShellScript "screenshot-command" ''
          SCREENSHOT_DIR=~/Pictures/Screenshots
          FILENAME=$(date +%Y-%m-%d_%H-%M-%S)
          mkdir -p $SCREENSHOT_DIR
          ${lib.getExe pkgs.hyprshot} -m ${mode} -z -s -o $SCREENSHOT_DIR -f $FILENAME.png
          sleep 0.5 # Wait for the screenshot to be saved
          ${lib.getExe pkgs.swappy} -f $SCREENSHOT_DIR/$FILENAME.png
        '';
    in
    {
      imports = [
        inputs.self.homeModules.rofi
        inputs.self.homeModules.keybindingDefaults
      ];

      # msnap is mango-only; Hyprland keeps hyprshot + swappy
      keybindings.providers = config.lib.keybindings.mkProvider "hyprshot" {
        actions = {
          screenshotRegion = "${screenshot-command "region"}";
          screenshotWindow = "${screenshot-command "window"}";
          screenshotScreen = "${screenshot-command "output"}";
        };
      };
      keybindings.actions = {
        screenshotRegion.provider = lib.mkDefault "hyprshot";
        screenshotWindow.provider = lib.mkDefault "hyprshot";
        screenshotScreen.provider = lib.mkDefault "hyprshot";
      };

      xdg.configFile = {
        "swappy/config".text = ''
          [Default]
          save_dir=~/Pictures/Screenshots
          save_filename_format=%Y-%m-%d_%H-%M-%S.png
        '';
      };

      wayland.windowManager.hyprland.settings =
        let
          render =
            bind: "${lib.concatMapStringsSep " " lib.toUpper bind.mods}, ${bind.key}, exec, ${bind.command}";
          bindsWhere =
            locked: repeat:
            map render (
              builtins.filter (bind: bind.locked == locked && bind.repeat == repeat) config.keybindings.binds
            );
        in
        {
          "$mod" = lib.toUpper config.keybindings.mod;
          bind = [
            # General system
            "$mod, C, killactive"
            "$mod, delete, exit"
            "$mod, F, fullscreen"
            "$mod, space, togglefloating"

            # Move focus
            "$mod, left, movefocus, l"
            "$mod, right, movefocus, r"
            "$mod, up, movefocus, u"
            "$mod, down, movefocus, d"

            # Move windows
            "$mod SHIFT, left, movewindow, l"
            "$mod SHIFT, right, movewindow, r"
            "$mod SHIFT, up, movewindow, u"
            "$mod SHIFT, down, movewindow, d"

            # Special workspace (scratchpad)
            "$mod, Z, togglespecialworkspace, magic"
            "$mod SHIFT, Z, movetoworkspace, special:magic"

            # Scroll through existing workspaces
            "$mod, mouse_down, workspace, e+1"
            "$mod, mouse_up, workspace, e-1"
          ]
          # Launch and trigger actions from the shared keybindings
          ++ bindsWhere false false
          ++ (
            # Workspaces
            # binds $mod + [shift +] {1..9} to [move to] workspace {1..9}
            builtins.concatLists (
              builtins.genList (
                i:
                let
                  ws = i + 1;
                in
                [
                  "$mod, code:1${toString i}, workspace, ${toString ws}"
                  "$mod SHIFT, code:1${toString i}, movetoworkspace, ${toString ws}"
                ]
              ) 9
            )
          );
          bindm = [
            # Move/resize windows
            "$mod, mouse:272, movewindow"
            "$mod, mouse:273, resizewindow"
          ];
          bindel = bindsWhere true true;
          bindl = bindsWhere true false;
          binde = bindsWhere false true;
        };
    };
}
