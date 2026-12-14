# rofi script mode: lists enabled outputs, then records the chosen one for xdpw.
case "${ROFI_RETV:-0}" in
  0)
    printf '\0prompt\x1fScreen\n'
    printf '\0no-custom\x1ftrue\n'
    wlr-randr --json | jq -r '.[] | select(.enabled) | .name' | while IFS= read -r name; do
      case "$name" in
        eDP-*) icon=computer-laptop ;;
        *) icon=video-display ;;
      esac
      # The label is decoration; info carries the exact output name back on selection.
      printf 'Entire screen — %s\0info\x1f%s\x1ficon\x1f%s\n' "$name" "$name" "$icon"
    done
    ;;
  1)
    # Exact format xdpw parses from the chooser's stdout.
    printf 'Monitor: %s\n' "$ROFI_INFO" > "$XDPW_RESULT"
    ;;
esac
