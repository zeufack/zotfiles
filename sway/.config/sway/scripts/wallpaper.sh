#!/usr/bin/env sh
# Wallpaper, first one found:
#   1. ~/.local/state/zot/wallpaper                         (picked with wallpaper-set)
#   2. ~/Pictures/wallpaper.{jpg,jpeg,png,webp,jxl}        (your own, wins over themes)
#   3. ~/.config/themes/current/wallpaper.{...}            (shipped with the theme)
# Without any, sway keeps Fedora's default from `output * bg` in the config.
picked="${XDG_STATE_HOME:-$HOME/.local/state}/zot/wallpaper"
# -f follows the link, so a picked image that was deleted is skipped
if [ -f "$picked" ]; then
    exec swaymsg output '*' bg "$(readlink -f "$picked")" fill >/dev/null
fi
for base in "$HOME/Pictures/wallpaper" "$HOME/.config/themes/current/wallpaper"; do
    for ext in jpg jpeg png webp jxl; do
        if [ -f "$base.$ext" ]; then
            exec swaymsg output '*' bg "$base.$ext" fill >/dev/null
        fi
    done
done
# Nothing found (e.g. after wallpaper-set --clear): back to Fedora's default
exec swaymsg output '*' bg /usr/share/backgrounds/default.jxl fill >/dev/null
