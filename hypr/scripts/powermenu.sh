#!/usr/bin/env bash
options="Lock\nLogout\nSuspend\nReboot\nShutdown"

if command -v anyrun >/dev/null; then
    choice=$(printf "$options" | anyrun --plugins libstdin.so --show-results-immediately true --hide-icons true)
else
    choice=$(printf "$options" | wofi --dmenu --prompt Power)
fi

case "$choice" in
    Lock*) loginctl lock-session ;;
    Logout*) command -v hyprshutdown >/dev/null && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()' ;;
    Suspend*) systemctl suspend ;;
    Reboot*) systemctl reboot ;;
    Shutdown*) systemctl poweroff ;;
esac
