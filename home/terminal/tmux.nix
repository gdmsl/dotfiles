# tmux. Also the multiplexer for remote hosts.

{ pkgs, ... }:

{
  programs.tmux = {
    enable = true;
    baseIndex = 1; # windows and panes
    mouse = true;
    terminal = "screen-256color";

    plugins = with pkgs.tmuxPlugins; [
      sensible
      yank # copy to the system clipboard, finds wl-copy itself
      cpu
      better-mouse-mode
    ];

    extraConfig = ''
      # True colour
      set -ga terminal-overrides ",*256col*:Tc"
      set-option -ga terminal-overrides ",alacritty:Tc"

      # Accept OSC 52 from programs inside tmux and pass it to the terminal, so
      # a remote Neovim can set the local clipboard.
      set -s set-clipboard on

      set -gw window-status-current-style bold
    '';
  };
}
