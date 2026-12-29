# Luciole draws itself with Wayland + OpenGL ES, so neither the GTK nor the Qt
# theme reaches it. With `color_scheme = "auto"` it reads the palette Noctalia
# writes to ~/.config/luciole/colors.toml, and uses its built-in dark palette
# when that file is missing. Fonts come from gtk-3.0/settings.ini (gtk.nix).
#
# Trash and network places need the gvfs daemon (home/packages.nix).
#
# `settings` becomes a read-only config.toml, validated at build time. The
# in-app Settings screen writes settings.toml, which overrides it.
# Keys: https://docs.noctalia.dev/luciole/configuration/

{ config, inputs, ... }:

{
  imports = [ inputs.luciole.homeModules.default ];

  programs.luciole = {
    enable = true;
    settings = {
      schema_version = 1;
      browser.color_scheme = "auto";
    };
  };

  # Nautilus and Luciole both ship a D-Bus service for
  # org.freedesktop.FileManager1, the interface behind "Show in folder" and
  # "Open containing folder". A service file in ~/.local/share takes
  # precedence over the profile ones, so this makes Luciole answer.
  # Directories themselves open in Luciole through mimeApps in xdg.nix.
  xdg.dataFile."dbus-1/services/org.freedesktop.FileManager1.service".source =
    "${config.programs.luciole.package}/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service";
}
