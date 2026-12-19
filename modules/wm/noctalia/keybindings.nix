{ inputs, ... }:
{
  flake.homeModules.noctalia =
    { config, lib, ... }:
    let
      noctalia = lib.getExe config.programs.noctalia.package;
    in
    {
      imports = [ inputs.self.homeModules.keybindings ];

      # A host takes all of these with keybindings.prefer = [ "noctalia" ]
      keybindings.providers = config.lib.keybindings.mkProvider "noctalia" {
        actions = {
          launcher = "${noctalia} msg panel-toggle launcher";
          emoji = "${noctalia} msg panel-toggle launcher /emo";
          run = "${noctalia} msg panel-toggle launcher /run";
          colorPicker = "${noctalia} msg color-pick";
          lock = "${noctalia} msg session lock";
          screenshotRegion = "${noctalia} msg screenshot-region";
          screenshotWindow = "${noctalia} msg screenshot-window";
          screenshotScreen = "${noctalia} msg screenshot-fullscreen";
          brightnessUp = "${noctalia} msg brightness-up";
          brightnessDown = "${noctalia} msg brightness-down";
          volumeUp = "${noctalia} msg volume-up";
          volumeDown = "${noctalia} msg volume-down";
          volumeMute = "${noctalia} msg volume-mute";
          mediaNext = "${noctalia} msg media next";
          mediaPlay = "${noctalia} msg media toggle";
          mediaPrev = "${noctalia} msg media previous";
          dmenu = "${noctalia} dmenu";
        };
      };

    };
}
