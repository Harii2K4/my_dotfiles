!#/bin/bash

query=$(rofi -dmenu -theme ~/.config/rofi/themes/cyberpunk-spotlight.rasi)
[ -z "$query" ] && exit
brave "https://search.brave.com/search?q=$query"
