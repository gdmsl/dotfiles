#!/bin/sh
# Rename the active Hyprland workspace.
#
# fuzzel --prompt-only is a plain input box with no list. Empty input (Escape,
# or Enter on an empty box) keeps the current name. :shortcode: becomes an emoji,
# see `emojize`.
name=$(fuzzel --config "$HOME/.config/fuzzel/prompt.ini" \
  --dmenu --prompt-only "rename workspace ❯ " </dev/null \
  | emojize)
[ -n "$name" ] || exit 0

# hyprctl evaluates the argument as Lua, so escape the name for a string literal.
name=$(printf '%s' "$name" | sed 's/[\\"]/\\&/g')
id=$(hyprctl activeworkspace -j | jq -r '.id')
hyprctl dispatch "hl.dsp.workspace.rename({ workspace = $id, name = \"$name\" })"
