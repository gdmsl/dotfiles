-- Hyprland entry point. Each require("foo") loads ~/.config/hypr/foo.lua.

-- Monitors and workspaces
require("monitors")
require("workspaces")

-- Cursor
require("conf.cursor")

-- Environment variables (hl.env)
require("conf.environment")

-- Keyboard / input
require("conf.keyboard")

-- Look and feel
require("conf.window")        -- general (gaps, borders, layout)
require("conf.group")         -- group border colors
require("conf.decoration")    -- rounding, blur, shadow, opacity
require("conf.layout")        -- dwindle + master tuning
require("conf.gestures")      -- touchpad swipe
require("conf.devices")       -- per-device tweaks
require("conf.misc")          -- misc compositor toggles

-- Keybindings, window rules, animations
require("conf.keybindings")
require("conf.windowrule")
require("conf.animations")
