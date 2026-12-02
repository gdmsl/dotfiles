# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  luciole.nix — Luciole, Noctalia's file manager                            ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Luciole draws itself with Wayland + OpenGL ES, so neither the GTK nor the Qt
# theme reaches it. With `color_scheme = "auto"` it reads the palette Noctalia
# writes to ~/.config/luciole/colors.toml, and falls back to its built-in dark
# palette when that file is missing. Fonts come from gtk-3.0/settings.ini and
# pinned folders from gtk-3.0/bookmarks, both set up in gtk.nix.
#
# The upstream package wraps its optional helpers (ffmpeg, poppler, bwrap,
# 7-Zip, xdg-terminal-exec) onto PATH. Trash and network places need the gvfs
# daemon, which packages.nix provides.
#
# `settings` becomes a read-only config.toml, validated at build time. The
# in-app Settings screen still works: it writes settings.toml, which overrides
# config.toml. See https://docs.noctalia.dev/luciole/configuration/ for keys.

{ inputs, ... }:

{
  imports = [ inputs.luciole.homeModules.default ];

  programs.luciole = {
    enable = true;
    settings = {
      schema_version = 1;
      browser.color_scheme = "auto";
    };
  };
}
