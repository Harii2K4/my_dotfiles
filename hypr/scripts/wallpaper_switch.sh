#!/bin/bash
case $1 in
    1)
        WALLP=~/Pictures/wallpapers/7-akane.jpg
        ;;
    2)
        WALLP=~/Pictures/wallpapers/anime_girl.png
        ;;
    3)
        WALLP=~/Pictures/wallpapers/spotify_ws.png
        ;;
    4)
        WALLP=~/Pictures/wallpapers/4-akane.jpg
        ;;
    5)
        WALLP=~/Pictures/wallpapers/starry_night.jpg
        ;;

    6)
        WALLP=~/Pictures/wallpapers/2-osaka-jade-bg.jpg
        ;;
    *)
        WALLP=~/Pictures/wallpapers/default_wallpaper.jpg
        ;;
esac

# 1. Update the wallpaper using awww
awww img $WALLP

# # 2. Update the system colors using pywal
wal -i "$WALLP" -n -s --iterative
# 3. Reload SwayNC to pick up new colors (assuming it sources from wal)
swaync-client -rs
