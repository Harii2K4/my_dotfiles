#!/usr/bin/env bash
dir="$HOME/.config/rofi/"
theme='keymap_lookup'

## Run
python getkeymap_hyprland.py|rofi \
    -dmenu -i \
    -theme ${dir}/${theme}.rasi
