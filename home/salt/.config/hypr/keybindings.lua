---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

---- PROGRAMS ----
local shot = [[hyprpicker -r -z & sleep 0.2; grim -s 1.5 -g "$(slurp)" - | wl-copy; kill $!]]
local terminal    = "ghostty"
local fileManager = "dolphin"      -- TODO
local menu        = "fuzzel" 
local sidebar     = "eww open --toggle drawer"
local browser     = "flatpak run app.zen_browser.zen"
local osd         = "~/.config/eww/scripts/osd.sh"
---- APPS ----


hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + TAB", hl.dsp.exec_cmd(sidebar))
--hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
--hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
--hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))

hl.bind(mainMod .. " + R", hl.dsp.submap("launch"))

hl.define_submap("launch", "reset", function()
    hl.bind("q",        hl.dsp.exec_cmd(terminal))
    hl.bind("e",        hl.dsp.exec_cmd(fileManager))
    hl.bind("b",        hl.dsp.exec_cmd(browser))
    hl.bind("escape",   hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)



---- WIN ACTIONS ----
 
hl.bind(mainMod .. " + C", hl.dsp.window.close()) 
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

hl.bind(mainMod .. " + grave",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

---- LAPTOP BUTTONS ----

--hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
--hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("systemctl suspend"))


hl.bind(mainMod .. " + Escape", hl.dsp.submap("power"))

hl.define_submap("power", "reset", function()
    hl.bind("s",        hl.dsp.exec_cmd("systemctl suspend"))
    --hl.bind("r",        hl.dsp.exec_cmd("systemctl reboot"))
    hl.bind("p",        hl.dsp.exec_cmd("systemctl poweroff"))
    hl.bind("e",        hl.dsp.exit())
    hl.bind("escape",   hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)



hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && " .. osd .. " vol"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && " .. osd .. " vol"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && " .. osd .. " vol"),     { locked = true})
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && " .. osd .. " mic"),   { locked = true})
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e2 set 10%+ && " .. osd .. " lum"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e2 set 10%- && " .. osd .. " lum"),                  { locked = true, repeating = true })

---- SCREENSHOT ----

--hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m region --freeze --clipboard-only"))
--hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region --freeze --clipboard-only"))
hl.bind("Print", hl.dsp.exec_cmd(shot))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(shot))
---- WORKSPACES ----

for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end
