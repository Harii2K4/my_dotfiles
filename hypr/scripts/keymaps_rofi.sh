#!/usr/bin/env bash
dir="$HOME/.config/rofi/"
hypr_dir="$HOME/.config/hypr/scripts/"
theme='keymap_lookup'

## Run
python ${hypr_dir}/getkeymap_hyprland.py|rofi \
    -dmenu -i \
    -theme ${dir}/${theme}.rasi

