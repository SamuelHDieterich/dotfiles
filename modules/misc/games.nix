{
  flake.nixosModules.games =
    { pkgs, ... }:
    let
      # Lutris hardcodes gtk2 in its FHS env, and evaluation refuses it as broken ahead of removal in NixOS 27.05.
      # Match on pname because comparing derivations would force gtk2 and trigger the refusal.
      # https://github.com/NixOS/nixpkgs/issues/410814
      lutrisWithoutGtk2 = pkgs.lutris.override {
        buildFHSEnv =
          args:
          pkgs.buildFHSEnv (
            args
            // {
              multiPkgs = fhsPkgs: builtins.filter (pkg: (pkg.pname or "") != "gtk+") (args.multiPkgs fhsPkgs);
            }
          );
      };
    in
    {
      programs = {
        steam.enable = true; # Steam launcher
        gamemode.enable = true; # Performance optimization tool
      };

      environment.systemPackages = with pkgs; [
        lutrisWithoutGtk2 # Game manager
        mangohud # Monitoring overlay for games
        ruffle # Flash emulator for playing old Flash games
        zenity # RUffle dependency for file dialogs
      ];
    };

  flake.homeModules.games =
    { pkgs, ... }:
    {
      # Written by hand because MangoHud draws rows in file order, and `programs.mangohud.settings` sorts them alphabetically.
      # Flags are written as `=1`, which MangoHud treats like the bare name, to keep the text valid INI.
      xdg.configFile."MangoHud/MangoHud.conf".text = /* ini */ ''
        legacy_layout=0

        # Look
        position=top-left
        offset_x=12
        offset_y=12
        round_corners=8
        background_color=000000
        background_alpha=0.55
        font_file=${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFontMono-Bold.ttf
        font_size=20
        font_size_secondary=14
        table_columns=5
        text_color=FFFFFF
        engine_color=D55FDE
        frametime_color=2BBAC5
        cpu_color=52ADF2
        gpu_color=89CA78
        ram_color=8A919E
        vram_color=8A919E

        # Frames
        fps=1
        fps_text=FPS
        fps_color_change=1
        fps_value=30,60
        fps_color=EF596F,E5C07B,89CA78
        frametime=1
        fps_metrics=avg,0.01
        frame_timing=1

        # CPU and memory, after a blank row
        custom_text=
        cpu_stats=1
        cpu_temp=1
        cpu_mhz=1
        cpu_load_change=1
        cpu_load_value=70,90
        cpu_load_color=FFFFFF,E5C07B,EF596F
        ram=1
        # MangoHud can't show the memory speed, and `exec` continues the row above it
        exec=echo $(${pkgs.systemd}/bin/udevadm info -p /devices/virtual/dmi/id --query=property --property=MEMORY_DEVICE_0_CONFIGURED_SPEED_MTS --value)MT/s
        procmem=1

        # GPU and its memory, after a blank row
        custom_text=
        gpu_stats=1
        gpu_temp=1
        gpu_core_clock=1
        gpu_power=1
        gpu_load_change=1
        gpu_load_value=80,97
        gpu_load_color=FFFFFF,E5C07B,EF596F
        vram=1
        gpu_mem_clock=1
        proc_vram=1
      '';
    };
}
