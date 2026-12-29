# navi: pick a command from raw/cheats/ and fill in its <variables>. Ctrl-G.
# The cheats are read from the checkout, so edits apply at once. hub reads the
# same files. Format: `navi info cheats-example`.

{ config, ... }:

{
  programs.navi = {
    enable = true;
    settings.cheats.paths = [ "${config.home.homeDirectory}/dotfiles/raw/cheats" ];
  };
}
