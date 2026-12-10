#!/bin/sh
# Super+V: toggle floating; a window that just became floating is sized to ~44% x 77% of the screen and centered.
# niri binds can't chain actions, hence the script. The floating resize also changes the tiled width,
# so the tiled width is saved on the way out and restored on the way back.
state=${XDG_RUNTIME_DIR:-/tmp}/niri-float-width
win=$(niri msg -j focused-window) || exit 0
id=$(printf '%s' "$win" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
niri msg action toggle-window-floating
if printf '%s' "$win" | grep -q '"is_floating":true'; then
  w=$(cat "$state.$id" 2>/dev/null) && niri msg action set-column-width "$w" && rm -f "$state.$id"
  exit 0
fi
mkdir -p "${state%/*}"
printf '%s' "$win" | grep -o '"tile_size":\[[0-9]*' | cut -d[ -f2 > "$state.$id"
niri msg action set-window-width 44%
niri msg action set-window-height 77%
# shortcut: fixed wait for the client to commit the new size before centering; raise it if windows land off-center
sleep 0.15
niri msg action center-window
