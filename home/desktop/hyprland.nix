# Hyprland, configured in Lua from raw/hypr/. Hyprland puts ~/.config/hypr on
# package.path, so the entry point require()s the other modules.
#
# Scripts in raw/hypr/scripts/ need the executable bit committed to git, or they
# won't be executable in the store. hyprlock and hypridle use hyprlang.

{ ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # Appended to the hyprland.lua that Home Manager generates.
    extraConfig = builtins.readFile ../../raw/hypr/hyprland.lua;
  };

  xdg.configFile = {
    "hypr/vars.lua".source = ../../raw/hypr/vars.lua;
    "hypr/monitors.lua".source = ../../raw/hypr/monitors.lua;
    "hypr/workspaces.lua".source = ../../raw/hypr/workspaces.lua;

    "hypr/hyprlock.conf".source = ../../raw/hypr/hyprlock.conf;
    "hypr/hypridle.conf".source = ../../raw/hypr/hypridle.conf;

    # Links each file rather than the directory.
    "hypr/conf" = {
      source = ../../raw/hypr/conf;
      recursive = true;
    };
    "hypr/scripts" = {
      source = ../../raw/hypr/scripts;
      recursive = true;
    };
  };
}
