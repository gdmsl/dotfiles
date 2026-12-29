# Home Manager runs its own portal service pointed at the user profile, so
# backends installed system-wide (system/default.nix) never appear there and
# have to be listed here too. A missing one shows up as screen sharing or file
# pickers silently not working.
#
# Niri has no portal of its own: it implements Mutter's ScreenCast D-Bus
# interface, which xdg-desktop-portal-gnome uses. The gtk portal covers file
# choosers and the rest. `config.<desktop>` is matched against
# $XDG_CURRENT_DESKTOP.

{ pkgs, ... }:

{
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
      xdg-desktop-portal-hyprland
    ];
    config = {
      common.default = [ "gtk" ];
      niri.default = [
        "gnome"
        "gtk"
      ];
      hyprland.default = [
        "hyprland"
        "gtk"
      ];
    };
  };
}
