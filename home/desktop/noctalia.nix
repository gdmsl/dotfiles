# Noctalia desktop shell: panel, tray, notifications. Its user service is in
# home/services.nix. Settings changed in its own menu are layered over
# config.toml. Keys: https://docs.noctalia.dev/v5

{ inputs, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  programs.noctalia = {
    enable = true;
    settings = {
      # Locking is hyprlock + hypridle. With noctalia's lock screen enabled it
      # also listens for logind's session-lock, and `loginctl lock-session`
      # reaches noctalia instead of hypridle.
      lockscreen.enabled = false;

      # Dots for inactive workspaces, a full pill only for the active one, so
      # many named workspaces still fit on one bar. SUPER+A lists them by name.
      widget.workspaces.style = "focus_hint";

      # Writes the active palette to ~/.config/luciole/colors.toml, which
      # Luciole picks up live (see luciole.nix).
      theme.templates = {
        enable_builtin_templates = true;
        builtin_ids = [ "luciole" ];
      };
    };
  };
}
