if [ "$(tty)" = "/dev/tty1" ]; then
  trap '' INT
  exec uwsm start hyprland.desktop
fi
