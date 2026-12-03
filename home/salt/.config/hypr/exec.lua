-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function ()

    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("mako")
    hl.exec_cmd("eww daemon")
--    hl.exec_cmd("awww-daemon & && sleep 0.5 && awww img ~/Pictures/wallpapers/tech.png")
end)
