#!/usr/bin/env bash

# Check if bluetooth is powered on
powered=$(bluetoothctl <<< "show" | grep "Powered" | awk '{print $2}')

if [[ "$powered" != "yes" ]]; then
    # Bluetooth is OFF
    echo '{"text": "󰂲 Off", "class": "bt-off"}'
else
    # Check if a device is connected
    connected=$(bluetoothctl <<< "info" | grep "Connected" | awk '{print $2}')

    if [[ "$connected" == "yes" ]]; then
        # Bluetooth is ON and CONNECTED
        # Extract the name, keeping it short for the bar
        device=$(bluetoothctl <<< "info" | grep "Name" | cut -d ' ' -f2-)
        echo "{\"text\": \"󰂱 $device\", \"class\": \"bt-on\"}"
    else
        # Bluetooth is ON but DISCONNECTED
        echo '{"text": "󰂯 On", "class": "bt-idle"}'
    fi
fi

