for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor   = i <= 4 and "eDP-1" or "HDMI-A-1",
        default   = (i == 1 or i == 5),
    })
  end
