{ inputs, ... }:
{
  flake.nixosModules.mangowc =
    { ... }:
    {
      imports = [
        inputs.mangowc.nixosModules.mango
        inputs.self.nixosModules.wayland
      ];
      programs.mango.enable = true;
    };

  flake.homeModules.mangowc = {
    imports = [ inputs.mangowc.hmModules.mango ];
    wayland.windowManager.mango = {
      enable = true;
      systemd = {
        enable = true;
        variables = [ "--all" ];
      };
      # This should be a temporary workaround
      autostart_sh = "dbus-update-activation-environment --systemd --all";
    };
  };
}
