-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/

-- TrackPoint as a scroll stick: hold the middle button and push the nub. The
-- name comes from `hyprctl devices`.
hl.device({
    name          = "tpps/2-elan-trackpoint",
    scroll_method = "on_button_down",
    scroll_button = 274,  -- BTN_MIDDLE
})
