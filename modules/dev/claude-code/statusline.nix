{ inputs, ... }:
{
  flake.homeModules.claudeCode =
    { lib, pkgs, ... }:
    let
      ccstatusline = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.ccstatusline;

      # Widgets, one list per line
      identity = [
        {
          type = "model";
          color = "cyan";
          rawValue = true;
        }
        {
          type = "thinking-effort";
          color = "brightBlack";
          rawValue = true;
        }
        {
          type = "current-working-dir";
          color = "blue";
          rawValue = true;
          metadata.segments = "1";
        }
        {
          type = "git-branch";
          color = "magenta";
          metadata.hide = "no-git";
        }
        {
          type = "git-worktree";
          color = "brightBlack";
          metadata.hide = "no-git";
        }
        {
          type = "git-changes";
          color = "yellow";
          metadata.hide = "no-git";
        }
        { type = "flex-separator"; }
        {
          type = "git-review";
          color = "green";
          metadata.hide = "no-git,no-data";
        }
      ];
      budget = [
        {
          type = "context-bar";
          color = "cyan";
          metadata.label = "ctx ";
        }
        {
          type = "session-usage";
          color = "yellow";
          metadata = {
            display = "progress-short";
            hide = "no-data";
          };
        }
        {
          type = "reset-timer";
          color = "brightBlack";
          rawValue = true;
          metadata.compact = "true";
        }
        {
          type = "weekly-usage";
          color = "green";
          metadata = {
            display = "progress-short";
            hide = "no-data";
            label = "7d: ";
          };
        }
        {
          type = "weekly-reset-timer";
          color = "brightBlack";
          rawValue = true;
          metadata.compact = "true";
        }
        {
          type = "cache-timer";
          color = "brightRed";
        }
        {
          type = "cache-hit-rate";
          color = "brightBlack";
          metadata.label = "hit ";
        }
      ];

      settings = (pkgs.formats.json { }).generate "ccstatusline-settings.json" {
        version = 4;
        colorLevel = 3; # Truecolor
        defaultPadding = " ";
        # Every widget needs an id unique across lines
        lines =
          lib.imap0
            (line: lib.imap0 (position: widget: widget // { id = "${toString line}-${toString position}"; }))
            [
              identity
              budget
            ];
      };
    in
    {
      programs.claude-code.settings.statusLine = lib.mkDefault {
        type = "command";
        command = "${lib.getExe ccstatusline} --config ${settings}";
        refreshInterval = 1; # Seconds; keeps the countdowns live
      };
    };
}
