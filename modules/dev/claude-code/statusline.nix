{ inputs, ... }:
{
  flake.homeModules.claudeCode =
    { lib, pkgs, ... }:
    let
      ccstatusline = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.ccstatusline;

      # Close to Claude Code's dark theme
      orange = "hex:D77757";
      green = "hex:4EBA65";
      yellow = "hex:FFC107";
      red = "hex:FF6B80";
      blue = "hex:93A5FF";
      violet = "hex:AF87FF";
      grey = "hex:999999";

      # Widgets print bare values; the grey labels are separate so each value can have its own colour
      value = color: type: {
        inherit type color;
        rawValue = true;
        numberFormat.style = "whole";
      };
      withMetadata = metadata: widget: widget // { inherit metadata; };
      # Session totals, so the four token types and the cost describe the same thing
      ofSession = withMetadata { cacheScopeSession = "true"; };
      limit =
        color: type:
        withMetadata {
          display = "slider";
          hide = "no-data";
        } (value color type);
      countdown =
        type:
        withMetadata {
          compact = "true";
          hide = "no-data";
        } (value grey type);

      # Glued to the next widget, and hidden along with it
      text = customText: {
        type = "custom-text";
        inherit customText;
        color = grey;
        merge = "no-padding";
        metadata.hide = "merge-target-hidden";
      };
      labeled = label: widget: [
        (text "${label} ")
        widget
      ];
      separator = character: {
        type = "separator";
        inherit character;
        color = "hex:505050";
      };
      space = separator " ";
      gap = separator "  ";
      divider = separator " │ ";

      # Truncation cuts each line from the right
      overview = lib.flatten [
        (value orange "model")
        space
        (value grey "thinking-effort")
        divider
        (labeled "ctx" (value green "context-length"))
        (text "/")
        (value grey "context-window")
        space
        (value green "context-percentage")
        divider
        (labeled "cache" (
          withMetadata {
            compact = "true";
            symbolFresh = "";
          } (value red "cache-timer")
        ))
        divider
        (withMetadata { fishStyle = "true"; } (value blue "current-working-dir"))
        space
        (withMetadata { hide = "no-git"; } (value violet "git-branch" // { maxWidth = 24; }))
      ];
      tokens = lib.flatten [
        (labeled "read" (ofSession (value blue "cache-read")))
        gap
        (labeled "write" (ofSession (value yellow "cache-write")))
        gap
        (labeled "new" (value violet "tokens-input"))
        gap
        (labeled "out" (value green "tokens-output"))
        gap
        (value orange "session-cost" // { numberFormat.style = "precise"; })
      ];
      limits = lib.flatten [
        (labeled "5h" (limit yellow "session-usage"))
        space
        (countdown "reset-timer")
        gap
        (labeled "7d" (limit green "weekly-usage"))
        space
        (countdown "weekly-reset-timer")
      ];

      settings = (pkgs.formats.json { }).generate "ccstatusline-settings.json" {
        version = 4;
        colorLevel = 3; # Truecolor
        defaultPadding = "";
        # Every widget needs an id unique across lines
        lines =
          lib.imap0
            (line: lib.imap0 (position: widget: widget // { id = "${toString line}-${toString position}"; }))
            [
              overview
              tokens
              limits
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
