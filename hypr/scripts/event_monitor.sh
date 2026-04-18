#!/bin/bash
echo $1
handle() {
  case $1 in
    "workspace>>"*)
        # Extract the workspace ID (e.g., "3" from "workspace>>3")
        # -d '>' sets the delimiter to '>'
        # -f 3 grabs the 3rd field
        ws_id=$(echo "$1" | cut -d'>' -f3)

        # Run the wallpaper sync script
        ~/.config/hypr/scripts/wallpaper_switch.sh "$ws_id"
        ;;
    *)
        # Ignore workspacev2 and other events
        ;;
  esac
}

# Listen to Hyprland's socket
socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r line; do handle "$line"; done
