/*
  This module provides a nix implementation of sops, a tool for managing secrets. This module allows you to define secrets in a structured way, and then use them in your NixOS and Home Manager configurations.
  >> github.com/Mic92/sops-nix
*/

{ inputs, ... }:
{
  flake.modules.generic.sops =
    { pkgs, ... }:
    {
      sops = {
        # The default builds it from the host's nixpkgs, which recompiles it on every bump
        package = inputs.sops-nix.packages.${pkgs.stdenv.hostPlatform.system}.sops-install-secrets;

        defaultSopsFile = ../../secrets/secrets.yaml;
        defaultSopsFormat = "yaml";
      };
    };

  flake.nixosModules.sops =
    { pkgs, ... }:
    {
      # Modules that need sops import it too. The key makes repeated imports count once.
      key = "dotfiles#nixosModules.sops";
      imports = [
        inputs.sops-nix.nixosModules.sops
        inputs.self.modules.generic.sops
      ];

      # Activation runs before /home is mounted, so the key must be on the root filesystem.
      sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

      environment.systemPackages = with pkgs; [
        sops
      ];
    };

  flake.homeModules.sops =
    { config, pkgs, ... }:
    {
      key = "dotfiles#homeModules.sops";
      imports = [
        inputs.sops-nix.homeModules.sops
        inputs.self.modules.generic.sops
      ];

      sops.age.sshKeyFile = "${config.home.homeDirectory}/.ssh/id_ed25519";

      home.packages = with pkgs; [
        sops
      ];
    };
}
