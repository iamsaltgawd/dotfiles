------------------
---- MONITORS ----
------------------

---- MONITORS OPTIONS ----
--[[

'mode' 
  - "preferred" -> monitor recommended res and rr
  - "highres" -> highest res
  - "highrr" -> highest rr

'position'
  - "auto" -> default adds to right
  - "auto(-right/left/up/down" -> directional, after top left corner
  - ^ -center- -> after screen center

'disabled'
  = true -> off

'transform=' 
  0 -> normal (no transforms)
  1 -> 90 degrees
  2 -> 180 degrees
  3 -> 270 degrees
  4 -> flipped
  5 -> flipped + 90 degrees
  6 -> flipped + 180 degrees
  7 -> flipped + 270 degrees

'mirror'
  = "DP-2" -> copies the DP-2 monitor 
]]--

hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1800@120",
    position = "0x0",
    scale    = 1.5,
    bitdepth = 10
})

hl.monitor({
    output = "desc:Lenovo Group Limited LOQ 24-10 UTW1LHW5",
    mode = "1920x1080@200",
    position = "-1920x0",
    scale = 1,
})
hl.monitor({
    output = "desc:Dell Inc. DELL E2422HS 8DKP0S3",
    mode = "preferred",
    position = "-1920x0",
    scale = 1,
})
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1
})
