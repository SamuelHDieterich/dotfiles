{
  flake.homeModules.mangowc =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # noctalia draws the wallpaper itself
      useWbg = !config.programs.noctalia.enable;
    in
    {
      wayland.windowManager.mango.settings.exec_once = [
        "nm-applet" # networkmanagerapplet
      ]
      ++ lib.optional useWbg "wbg -s ~/Pictures/Wallpaper/wallpaper";

      home.packages =
        with pkgs;
        [
          networkmanagerapplet
        ]
        ++ lib.optional useWbg wbg;
    };
}
