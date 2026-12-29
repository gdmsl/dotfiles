# Zsh, the fallback shell for machines that default to it.

{ config, lib, ... }:

let
  aliases = import ./_aliases.nix;
in
{
  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";

    history = {
      size = 50000;
      save = 50000;
    };

    defaultKeymap = "viins";

    initContent = lib.mkMerge [
      # Reset whatever a system zshrc set (shared clusters). Must run before
      # Home Manager's setopts, which it would otherwise undo.
      (lib.mkOrder 500 "emulate -R zsh")
      ''
        # Machine-specific config kept out of Nix
        [ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

        # Faster Esc in vi mode (unit: 10 ms)
        export KEYTIMEOUT=1

        setopt hist_reduce_blanks append_history

        setopt auto_cd interactive_comments glob_dots

        zstyle ':completion:*' menu select
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'  # case-insensitive completion
      ''
    ];

    shellAliases = aliases.commands // aliases.listing;
  };
}
