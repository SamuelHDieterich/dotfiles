{ inputs, ... }:
{
  flake.modules.generic.xdg =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      xdg.portal = {
        enable = true;
        config.common.default = [
          "wlr"
          "gtk"
        ];
        extraPortals = with pkgs; [
          xdg-desktop-portal-wlr
          xdg-desktop-portal-gtk
        ];
        xdgOpenUsePortal = true;
      };
    };

  flake.nixosModules.xdg =
    { pkgs, ... }:
    let
      # xdpw's default chooser looks up menu binaries by bare name, which its service PATH lacks,
      # so ship a self-contained rofi picker with one script mode (tab) each for screens and windows.
      # Every tool the scripts call belongs in runtimeInputs for the same reason.
      xdpwScreens = pkgs.writeShellApplication {
        name = "xdpw-screens";
        runtimeInputs = with pkgs; [
          wlr-randr
          jq
        ];
        text = builtins.readFile ./xdpw-chooser/screens.sh;
      };
      xdpwWindows = pkgs.writeShellApplication {
        name = "xdpw-windows";
        runtimeInputs = with pkgs; [
          lswt # Lists Wayland toplevels
          jq
          gnused # sed
          coreutils # head, id
        ];
        text = builtins.readFile ./xdpw-chooser/windows.sh;
      };
      # Mode paths are baked into the script, not passed as flags: see chooser_cmd below.
      xdpwChooser = pkgs.writeShellApplication {
        name = "xdpw-chooser";
        runtimeInputs = with pkgs; [
          rofi
          coreutils # mktemp, cat, rm
        ];
        text =
          builtins.replaceStrings
            [ "@screens_bin@" "@windows_bin@" ]
            [
              "${xdpwScreens}/bin/xdpw-screens"
              "${xdpwWindows}/bin/xdpw-windows"
            ]
            (builtins.readFile ./xdpw-chooser/launcher.sh);
      };
    in
    {
      imports = [
        inputs.self.modules.generic.xdg
      ];

      xdg.portal.wlr.settings.screencast = {
        chooser_type = "simple";
        # Must stay a bare path on one line: xdpw's ini parser silently truncates lines past 200 bytes,
        # and with continuation lines only the last one survives.
        chooser_cmd = "${xdpwChooser}/bin/xdpw-chooser";
        # Intel Arrow Lake-U (i915) exposes GPU-composited surfaces (e.g.Firefox)
        # as dmabufs with implicit/tiled modifiers that wlr-screencopy can't read
        # directly, producing a black frame instead of an error.
        # Forcing linear buffers trades a bit of capture performance for correctness.
        force_mod_linear = true;
      };
    };

  flake.homeModules.xdg = {
    imports = [
      inputs.self.modules.generic.xdg
    ];
  };
}
