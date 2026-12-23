{
  # Vesktop over the official client: native Wayland and PipeWire screen sharing through the portal on wlroots compositors
  flake.homeModules.discord = {
    programs.vesktop.enable = true;
  };
}
