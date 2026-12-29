-- https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- `match` values are regexes.

-- Float dialogs by class, then by title.
for _, cls in ipairs({
    "confirm", "dialog", "download", "notification", "error", "splash",
    "confirmreset", "pavucontrol-qt", "pavucontrol",
    "^(pavucontrol)$", "^(nm-connection-editor)$",
}) do
    hl.window_rule({ match = { class = cls }, float = true })
end

for _, t in ipairs({ "Open File", "Open files", "Save As", "branchdialog" }) do
    hl.window_rule({ match = { title = t }, float = true })
end

-- Idle inhibitor hints — keep displays awake while watching media.
hl.window_rule({ match = { class = "mpv" },     idle_inhibit = "focus" })
hl.window_rule({ match = { class = "firefox" }, idle_inhibit = "fullscreen" })

-- These browsers like to ask for floating.
for _, cls in ipairs({ "^(Microsoft-edge)$", "^(Brave-browser)$", "^(Chromium)$" }) do
    hl.window_rule({ match = { class = cls }, tile = true })
end

-- Teams' pop-out meeting/chat window: floating and pinned across workspaces.
-- The main window's title carries a " - ..." suffix, so this only hits the pop-out.
hl.window_rule({
    match = { class = "^(microsoft-edge)$", title = "^(Microsoft Teams \\(PWA\\))$" },
    float = true,
    pin   = true,
})
