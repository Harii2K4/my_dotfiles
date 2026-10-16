#!/bin/sh
# Switch catppuccin between flavors at runtime: catppuccin-flavor.sh latte|mocha
# catppuccin sets its colors with -o (keep existing), so drop that to overwrite.
f="$HOME/.config/tmux/plugins/catppuccin/tmux/themes/catppuccin_$1_tmux.conf"
[ -f "$f" ] || { echo "no catppuccin flavor: $1" >&2; exit 1; }
sed 's/set -ogq/set -gq/' "$f" | tmux source-file -
# set with -F, so it has to be re-expanded with the new colors
tmux set -gF window-status-separator "#[bg=#{@thm_crust},fg=#{@thm_blue}]│"
