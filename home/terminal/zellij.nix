# Zellij. The config is raw KDL; system/shed.nix rewrites `Quit;` in it.

{
  programs.zellij.enable = true;

  xdg.configFile."zellij/config.kdl".source = ../../raw/zellij/config.kdl;
}
