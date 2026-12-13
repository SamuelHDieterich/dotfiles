{
  flake.homeModules.kanshi = {
    services.kanshi = {
      enable = true;
      settings = [
        {
          profile.name = "undocked";
          profile.outputs = [ { criteria = "eDP-1"; } ];
        }
        {
          profile.name = "semi-docked";
          profile.outputs = [
            {
              criteria = "eDP-1";
              position = "0,0";
            }
            {
              criteria = "HDMI-A-1";
              position = "1920,0";
            }
          ];
        }
        {
          profile.name = "fully-docked";
          profile.outputs = [
            {
              criteria = "Samsung Electric Company LC34G55T HX7LA00787";
              position = "0,0";
            }
            {
              criteria = "eDP-1";
              position = "3440,0";
            }
            {
              criteria = "LG Electronics LG ULTRAGEAR 403AZSPC0822";
              position = "5360,0";
            }
          ];
        }
      ];
    };
  };
}
