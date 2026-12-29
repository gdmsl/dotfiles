# GTK theme, icons, cursor and fonts. GNOME apps read dconf rather than the GTK
# settings files; Home Manager's gtk module writes the theme, icon, cursor and
# font there, the rest is set below.

{ config, pkgs, ... }:

{
  gtk = {
    enable = true;

    # `name` must match a directory under share/themes. A wrong name silently
    # falls back to the default theme.
    theme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-gtk-theme;
    };

    # Ships scalable variants of most icons, so Qt renders cleanly at odd sizes
    # like the 19x19 noctalia asks for.
    iconTheme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-icon-theme;
    };

    font = {
      name = "Inter";
      size = 11;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-xft-hinting = 1;
      gtk-xft-hintstyle = "hintslight";
    };

    gtk4 = {
      inherit (config.gtk) theme;
      extraConfig.gtk-application-prefer-dark-theme = true;
    };
  };

  # These are the files GUI theme switchers like nwg-look write. Home Manager
  # refuses to overwrite files it didn't create, so without `force` one run of
  # such a tool blocks every later theme change.
  xdg.configFile."gtk-3.0/settings.ini".force = true;
  xdg.configFile."gtk-4.0/settings.ini".force = true;
  xdg.configFile."gtk-4.0/gtk.css".force = true;
  xdg.dataFile."icons/default/index.theme".force = true;

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    font-hinting = "slight";
    text-scaling-factor = 1.0;
  };

  # The cursor for the compositor and, through gtk.enable, for GTK apps.
  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
  };
}
