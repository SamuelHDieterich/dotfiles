{ inputs, ... }:
{
  flake.homeModules.mangowc =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      msnap = inputs.msnap.packages.${pkgs.stdenv.hostPlatform.system}.msnap;
    in
    {
      imports = [
        inputs.self.homeModules.rofi
        inputs.self.homeModules.keybindingDefaults
      ];
      home.packages = [ msnap ]; # msnap on PATH for CLI + `msnap gui`

      keybindings.providers = config.lib.keybindings.mkProvider "msnap" {
        packages = [
          msnap # Screenshot and screencast tool for mango
        ];
        actions = {
          # The GUI picks region, window or screen itself, so it answers the default mode
          screenshotRegion = "${lib.getExe msnap} gui";
          screenshotWindow = {
            command = "${lib.getExe msnap} shot --window";
            # msnap reads the focused window from mango's mmsg through jq
            packages = with pkgs; [
              jq # JSON processor
            ];
          };
          screenshotScreen = "${lib.getExe msnap} shot";
        };
      };

      wayland.windowManager.mango.settings =
        let
          mod = lib.toUpper config.keybindings.mod;
          render =
            bind:
            let
              mods = if bind.mods == [ ] then "NONE" else lib.concatMapStringsSep "+" lib.toUpper bind.mods;
            in
            "${mods}, ${bind.key}, spawn, ${bind.command}";
          lockedBinds = builtins.filter (bind: bind.locked) config.keybindings.binds;
          unlockedBinds = builtins.filter (bind: !bind.locked) config.keybindings.binds;
        in
        {
          # Key bindings
          bind = [
            # General system
            "${mod}, C,         killclient"
            "${mod}, Backspace, reload_config"
            "${mod}, Delete,    quit"
            "${mod}, F,         togglefullscreen"
            "${mod}, Space,     togglefloating"

            # Monitor focus
            "${mod}+CTRL, Left,   focusmon, left"
            "${mod}+CTRL, Right,  focusmon, right"
            "${mod}+CTRL, Up,     focusmon, up"
            "${mod}+CTRL, Down,   focusmon, down"

            # Move window to other monitor
            "${mod}+CTRL+SHIFT, Left,   tagmon, left"
            "${mod}+CTRL+SHIFT, Right,  tagmon, right"
            "${mod}+CTRL+SHIFT, Up,     tagmon, up"
            "${mod}+CTRL+SHIFT, Down,   tagmon, down"

            # Swap focused tiled window with its neighbor
            "${mod}+SHIFT,  Left,   exchange_client, left"
            "${mod}+SHIFT,  Right,  exchange_client, right"
            "${mod}+SHIFT,  Up,     exchange_client, up"
            "${mod}+SHIFT,  Down,   exchange_client, down"

            # Focus
            "${mod},      Left,   focusdir,   left"
            "${mod},      Right,  focusdir,   right"
            "${mod},      Up,     focusdir,   up"
            "${mod},      Down,   focusdir,   down"
            "${mod}+ALT,  Left,   focusstack, prev"
            "${mod}+ALT,  Down,   focusstack, prev"
            "${mod}+ALT,  Right,  focusstack, next"
            "${mod}+ALT,  Up,     focusstack, next"

            # Switch window status
            "${mod},  g,    toggleglobal,"
            "ALT,     Tab,  toggleoverview,"

            # Layout manipulation
            "${mod},        Tab,    switch_layout"
            "${mod},        T,      setlayout, tile"
            "${mod},        M,      setlayout, monocle"
            "${mod}+SHIFT,  Return, zoom"
          ]
          # Launch and trigger actions from the shared keybindings
          ++ map render unlockedBinds
          ++ (
            # Tags
            # binds $mod + [shift +] {1..9} to [move to] tag {1..9}
            builtins.concatLists (
              builtins.genList (
                i:
                let
                  ws = i + 1;
                in
                [
                  "${mod},        ${toString ws}, view,       ${toString ws}, 0" # View tag
                  "${mod}+SHIFT,  ${toString ws}, tag,        ${toString ws}, 0" # Move to tag
                  "${mod}+ALT,    ${toString ws}, tagsilent,  ${toString ws}" # Move to tag without switching
                ]
              ) 9
            )
          );
          # Shared actions marked `locked`; mango has no repeat flag, so `repeat` is ignored here
          bindl = map render lockedBinds;
          # Mouse bindings
          mousebind = [
            # Window manipulation
            "${mod},      btn_left,   moveresize, curmove"
            "${mod},      btn_right,  moveresize, curresize"
            "${mod}+CTRL, btn_right,  killclient"
          ];
          # Axis bindings
          axisbind = [
            "${mod},  UP,   viewtoleft_have_client"
            "${mod},  DOWN, viewtoright_have_client"
          ];
          # Gesture bindings
          gesturebind = [
            # 3-finger: Window focus
            "NONE,  left,   3,  focusdir, left"
            "NONE,  right,  3,  focusdir, right"
            "NONE,  up,     3,  focusdir, up"
            "NONE,  down,   3,  focusdir, down"

            # 4-finger: Workspace navigation
            "NONE,  left,   4,  viewtoleft_have_client"
            "NONE,  right,  4,  viewtoright_have_client"
            "NONE,  up,     4,  toggleoverview"
            "NONE,  down,   4,  toggleoverview"
          ];
          switchbind = [
            "lid_on,  spawn_shell, loginctl lock-session"
            "lid_off, spawn,       ${lib.getExe pkgs.wlopm} --on '*'"
          ];
        };
    };
}
