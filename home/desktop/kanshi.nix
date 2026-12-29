# Switches the display layout when monitors come and go. Runs as a user service.

{ ... }:

{
  services.kanshi.enable = true;

  xdg.configFile."kanshi/config".source = ../../raw/kanshi/config;
}
