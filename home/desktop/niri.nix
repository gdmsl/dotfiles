# Niri has no Home Manager module, so the config is copied from raw/niri/.
# The compositor itself is enabled in system/default.nix.

{ ... }:

{
  xdg.configFile."niri/config.kdl".source = ../../raw/niri/config.kdl;
}
