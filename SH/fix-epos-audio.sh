#!/usr/bin/env bash

#epos script (this is here because i have epos headphones and they had some issues so I did some wiki stuff and this is what came out)
EPOS_CARD="bluez_card.00_16_94_80_9B_F1"

echo "Restarting PipeWire stack..."
systemctl --user restart pipewire pipewire-pulse wireplumber
sleep 1

echo "Forcing EPOS to A2DP profile..."
pactl set-card-profile "$EPOS_CARD" a2dp-sink 2>/dev/null

echo "Setting EPOS as default sink..."
EPOS_SINK=$(pactl list sinks short | awk '/bluez_output.*00_16_94_80_9B_F1.*a2dp/ {print $2}')
if [ -n "$EPOS_SINK" ]; then
    pactl set-default-sink "$EPOS_SINK"
    echo "EPOS A2DP sink set as default."
else
    echo "EPOS sink not found (is the headset connected?)."
fi

echo "Done."
