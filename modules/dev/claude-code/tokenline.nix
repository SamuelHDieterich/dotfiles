{ inputs, ... }:
{
  # Alternative status line: a host that imports this gets tokenline instead of the default one
  flake.homeModules.tokenline =
    { lib, pkgs, ... }:
    let
      # Upstream ships a single bash script. Wrap it so jq is on PATH rather than
      # rebuilding it with writeShellApplication, which would inject its own
      # `set -euo pipefail` into a script not written for it.
      tokenline =
        pkgs.runCommand "tokenline"
          {
            nativeBuildInputs = [ pkgs.makeWrapper ];
            meta.mainProgram = "tokenline";
          }
          ''
            install -Dm755 ${inputs.tokenline}/tokenline.sh $out/bin/tokenline

            wrapProgram $out/bin/tokenline \
              --prefix PATH : ${
                lib.makeBinPath (
                  with pkgs;
                  [
                    bash # `#!/usr/bin/env bash`, needs 4+
                    jq
                    gawk
                    coreutils
                  ]
                )
              }
          '';
    in
    {
      programs.claude-code.settings.statusLine = {
        type = "command";
        command = lib.getExe tokenline;
        refreshInterval = 1;
      };
    };
}
