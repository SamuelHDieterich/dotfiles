# Substituted at build time: xdpw's ini parser truncates chooser_cmd past 200 bytes, so the mode paths can't be flags.
screens_bin="@screens_bin@"
windows_bin="@windows_bin@"

# rofi script modes can't print the final choice to our stdout, so they write it here for us to emit after rofi exits.
XDPW_RESULT=$(mktemp)
export XDPW_RESULT
trap 'rm -f "$XDPW_RESULT"' EXIT

rofi \
  -show screens \
  -modes "screens:$screens_bin,windows:$windows_bin" \
  -show-icons \
  -kb-move-char-back 'Control+b' \
  -kb-move-char-forward 'Control+f' \
  -kb-mode-previous 'Left' \
  -kb-mode-next 'Right' \
  -theme-str '
    element-icon { size: 1.5em; }
    mode-switcher { margin: 12px 0px 0px 0px; spacing: 8px; }
    button { padding: 6px 12px; border-radius: 12px; text-color: @fg2; }
    button.selected { background-color: @bg3; text-color: @fg1; }
    mainbox { children: [ "inputbar", "mode-switcher", "listview" ]; }
  ' \
  || true # cancelling exits nonzero; an empty result file is the real signal

[ -s "$XDPW_RESULT" ] && cat "$XDPW_RESULT"
