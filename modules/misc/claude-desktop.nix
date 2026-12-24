{ inputs, ... }:
{
  flake.homeModules.claudeDesktop =
    { pkgs, ... }:
    {
      home.packages = [
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop # Claude desktop app
      ];
    };
}
