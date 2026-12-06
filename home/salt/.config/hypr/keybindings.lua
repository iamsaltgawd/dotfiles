---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"



---- PROGRAMS ----
local shot = [[hyprpicker -r -z & sleep 0.2; grim -s 1.5 -g "$(slurp)" - | wl-copy; kill $!]]
local rec = [[pkill -INT wf-recorder || wf-recorder -c libopenh264 -x yuv420p -g "$(slurp)" -f "$HOME/Videos/rec-$(date +%F_%H-%M-%S).mp4"]]
local terminal    = "foot"
local menu        = "fuzzel" 
local drawer      = "eww open --toggle drawer"
local browser     = "flatpak run app.zen_browser.zen"
local osd         = "~/.config/eww/scripts/osd.sh"
local askClaude   = [[q=$(fuzzel --dmenu --prompt-only "ask: " --width 60) && foot --app-id=ask-claude --working-directory="$HOME/dev" claude "$q"]] 



---- APPS ----

hl.bind(mainMod .. " + SHIFT + F23", hl.dsp.exec_cmd(askClaude))

hl.bind("MOD3 + Q", hl.dsp.exec_cmd(terminal))
hl.bind("MOD3 + B", hl.dsp.exec_cmd(browser))

hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + TAB", hl.dsp.exec_cmd(drawer))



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

hl.bind(mainMod .. " + Escape", hl.dsp.submap("power"))

hl.define_submap("power", "reset", function()
    hl.bind("s",        hl.dsp.exec_cmd("systemctl suspend"))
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



---- SCREEN CAPTURE----

hl.bind("Print", hl.dsp.exec_cmd(shot))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(shot))

hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd(rec))


---- WORKSPACES ----

for i = 1, 10 do
    local key = i % 10 
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end
