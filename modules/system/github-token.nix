/*
  This module gives Nix a GitHub token, which raises the API rate limit when fetching flakes.
  It brings in the sops module, and needs a key that can open the shared secrets.
*/

{ inputs, ... }:
{
  flake.modules.generic.githubToken =
    { config, ... }:
    {
      sops.secrets.GitHubToken = { };
      sops.templates.nix-access-token.content = ''
        access-tokens = github.com=${config.sops.placeholder.GitHubToken}
      '';
      nix.extraOptions = "!include ${config.sops.templates.nix-access-token.path}";
    };

  flake.nixosModules.githubToken = {
    imports = with inputs.self; [
      nixosModules.sops
      modules.generic.githubToken
    ];

    # Nix fetches flakes as the calling user, who must be able to read the token.
    sops.templates.nix-access-token = {
      group = "wheel";
      mode = "0440";
    };
  };

  flake.homeModules.githubToken.imports = with inputs.self; [
    homeModules.sops
    modules.generic.githubToken
  ];
}
