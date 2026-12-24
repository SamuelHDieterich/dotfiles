{ inputs, ... }:
{
  flake.nixosModules.luciole =
    { pkgs, ... }:
    let
      luciole = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      imports = [ inputs.luciole.nixosModules.default ];

      programs.luciole.enable = true;

      # Trash and remote folders (sftp, smb, WebDAV)
      services.gvfs.enable = true;

      # Luciole doubles as the Open/Save dialog; gtk stays as the fallback
      xdg.portal = {
        extraPortals = [
          luciole # FileChooser portal
        ];
        config.common."org.freedesktop.impl.portal.FileChooser" = [
          "luciole"
          "gtk"
        ];
      };

      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };

  flake.homeModules.luciole =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      luciole = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      imports = [ inputs.self.homeModules.keybindings ];

      # A host picks it with keybindings.actions.fileManager.provider = "luciole"
      keybindings.providers = config.lib.keybindings.mkProvider "luciole" {
        packages = [
          luciole # File manager
        ];
        actions.fileManager = lib.getExe luciole;
      };

      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };
}
