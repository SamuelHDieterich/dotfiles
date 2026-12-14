# rofi script mode: lists open toplevels, then records the chosen one for xdpw.

# App ids often differ from icon names, so prefer Icon= from the matching desktop entry.
app_icon() {
  local dir
  # xdpw's service environment may lack XDG_DATA_DIRS.
  local dirs="${XDG_DATA_DIRS:-/etc/profiles/per-user/${USER:-$(id -un)}/share:/run/current-system/sw/share}"
  for dir in ${XDG_DATA_HOME:-$HOME/.local/share} ${dirs//:/ }; do
    if [ -f "$dir/applications/$1.desktop" ]; then
      sed -n 's/^Icon=//p' "$dir/applications/$1.desktop" | head -n1
      return
    fi
  done
  printf '%s\n' "$1"
}

case "${ROFI_RETV:-0}" in
  0)
    printf '\0prompt\x1fWindow\n'
    printf '\0no-custom\x1ftrue\n'
    # Split on \x1f, not tab: read collapses runs of whitespace separators, so an empty app id would shift the title.
    lswt -j | jq -r '.toplevels[] | "\(.identifier)\u001f\(."app-id")\u001f\(.title)"' \
      | while IFS=$'\x1f' read -r id app title; do
          # The label is decoration; info carries the exact toplevel id back on selection.
          printf '%s: %s\0info\x1f%s\x1ficon\x1f%s\n' "$app" "$title" "$id" "$(app_icon "$app")"
        done
    ;;
  1)
    # Exact format xdpw parses from the chooser's stdout.
    printf 'Window: %s\n' "$ROFI_INFO" > "$XDPW_RESULT"
    ;;
esac
