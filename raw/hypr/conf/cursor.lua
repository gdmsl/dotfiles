-- Applies the cursor to the running compositor. GTK's copy of these settings
-- comes from home/desktop/gtk.nix.
local vars = require("vars")

hl.exec_cmd(string.format("hyprctl setcursor %s %d", vars.cursor_theme, vars.cursor_size))
