-- Monitors. The empty output is the catch-all. kanshi also runs under Hyprland.
-- https://wiki.hypr.land/Configuring/Basics/Monitors/

hl.monitor({ output = "eDP-1",    mode = "1920x1080", position = "0x0",  scale = 1     })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = "auto" })
hl.monitor({ output = "",         mode = "preferred", position = "auto", scale = "auto" })
