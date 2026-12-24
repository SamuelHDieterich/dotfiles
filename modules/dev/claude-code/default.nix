{ inputs, ... }:
{
  flake.homeModules.claudeCode =
    {
      config,
      lib,
      pkgs,
      ...
    }:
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

      officialPlugin = name: "${inputs.claude-plugins-official}/plugins/${name}";

      # The write-scope guard probes PATH for `py -3`, `python3` and `python`. Pin the interpreter.
      academic-research-skills = pkgs.runCommand "academic-research-skills-plugin" { } ''
        cp -r --no-preserve=mode,ownership ${inputs.academic-research-skills} $out

        substituteInPlace $out/hooks/run_guard.sh \
          --replace-fail 'for cand in "py -3" "python3" "python"; do' 'for cand in "${lib.getExe' pkgs.python3 "python3"}"; do'
      '';
    in
    {
      programs.claude-code = {
        enable = true;
        configDir = "${config.home.homeDirectory}/.claude";
        package = lib.mkDefault inputs.claude-code-nix.packages.${pkgs.stdenv.hostPlatform.system}.default;

        context = ./CLAUDE.md;
        rulesDir = ./rules;
        agents.fact-checker = ./agents/fact-checker.md; # Checks a draft's claims against primary sources

        skills = {
          python-stack = ./skills/python-stack;
          nix-dendritic = ./skills/nix-dendritic;
          devenv-workflow = ./skills/devenv-workflow;
          terraform = "${inputs.terraform-skill}/skills/terraform-skill";
          prompt-master = "${inputs.prompt-master}";
        };

        # Attribute names become the plugin directory names. A bare list would
        # derive them from store path basenames, which are unstable across bumps.
        plugins = {
          superpowers = "${inputs.superpowers}"; # Brainstorming, TDD, systematic debugging
          frontend-design = officialPlugin "frontend-design"; # Visual design guidance
          skill-creator = officialPlugin "skill-creator"; # Authoring and evaluating skills
          claude-md-management = officialPlugin "claude-md-management"; # Audit and refresh CLAUDE.md
          claude-security = officialPlugin "claude-security"; # On-demand vulnerability scan
          pr-review-toolkit = officialPlugin "pr-review-toolkit"; # PR review agents
          commit-commands = officialPlugin "commit-commands"; # /commit, /commit-push-pr
          academic-research-skills = academic-research-skills; # Research, paper writing, peer review
          flow = ./plugins/flow; # Idea to merged PR on any project and tracker, /flow:setup first
        };

        # The marketplace's `*-lsp` plugin dirs are just README+LICENSE; the
        # real config lives in the manifest, which personal-plugin symlinks skip.
        # Declare the servers directly, pinned to store paths.
        lspServers = {
          pyright = {
            command = lib.getExe' pkgs.pyright "pyright-langserver";
            args = [ "--stdio" ];
            extensionToLanguage = {
              ".py" = "python";
              ".pyi" = "python";
            };
          };
          rust-analyzer = {
            command = lib.getExe' pkgs.rust-analyzer "rust-analyzer";
            extensionToLanguage = {
              ".rs" = "rust";
            };
          };
          typescript = {
            command = lib.getExe' pkgs.typescript-language-server "typescript-language-server";
            args = [ "--stdio" ];
            extensionToLanguage = {
              ".ts" = "typescript";
              ".tsx" = "typescriptreact";
              ".mts" = "typescript";
              ".cts" = "typescript";
              ".js" = "javascript";
              ".jsx" = "javascriptreact";
              ".mjs" = "javascript";
              ".cjs" = "javascript";
            };
          };
        };

        settings = {
          promptCacheTtl = "1h";
          theme = "dark";
          spinnerTipsEnabled = false;
          syntaxHighlightingDisabled = false;
          attribution = {
            commit = "";
            pr = "";
            sessionUrl = false;
          };

          # Models write commands for bash; zsh aborts on an unquoted glob with no match.
          env.CLAUDE_CODE_SHELL = lib.getExe pkgs.bash;

          statusLine = {
            type = "command";
            command = lib.getExe tokenline;
            refreshInterval = 1;
          };

          permissions = {
            # Destructive and irreversible.
            deny = [
              "Bash(git branch -D:*)"
              "Bash(git push --force:*)"
              "Bash(git reset --hard:*)"
              "Read(**/secrets/**)"
              "Read(**/.env)"
            ];
            # Recoverable, but mine to trigger.
            ask = [
              "Bash(nixos-rebuild:*)"
              "Bash(nh os:*)"
              "Bash(nh home:*)"
              "Bash(tofu apply:*)"
              "Bash(tofu destroy:*)"
              "Bash(terragrunt apply:*)"
              "Bash(terragrunt destroy:*)"
              "Bash(gcloud auth print-access-token:*)"
            ];
          };
        };
      };
    };
}
