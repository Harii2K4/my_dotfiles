#!/bin/bash
# Extract the current value from ddcutil
brightness=$(ddcutil getvcp 10 | grep -oP 'current value =\s*\K[0-9]+')

# Output JSON for Waybar
echo "{\"text\": \"󰃠 $brightness%\", \"tooltip\": \"Brightness: $brightness%\", \"class\": \"backlight\", \"percentage\": $brightness}"
