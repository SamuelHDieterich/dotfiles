{ inputs, ... }:
{
  flake.homeModules.claudeDesktop =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      options.claudeDesktop.passwordStore = lib.mkOption {
        type = lib.types.nullOr (
          lib.types.enum [
            "basic"
            "gnome-libsecret"
            "kwallet"
            "kwallet5"
            "kwallet6"
          ]
        );
        default =
          if
            config.services.gnome-keyring.enable || (osConfig.services.gnome.gnome-keyring.enable or false)
          then
            "gnome-libsecret"
          else
            null;
        defaultText = lib.literalMD "`gnome-libsecret` when NixOS or home-manager enables GNOME Keyring, otherwise `null`";
        description = "Where Claude Desktop keeps its secrets. `null` lets the app detect it. Set it when the keyring is managed outside of Nix.";
      };

      config.home.packages = [
        # On a desktop it doesn't recognise, the app only trusts the keyring with every secret when the store is explicit.
        (inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop.override {
          commandLineArgs = lib.optionalString (
            config.claudeDesktop.passwordStore != null
          ) "--password-store=${config.claudeDesktop.passwordStore}";
        }) # Claude desktop app
      ];
    };
}
