{ pkgs, ... }:

{
  home.packages = with pkgs; [
    claude-code
    # Claude Code plugin hooks run as `node -e "…"`, and the claude-code
    # wrapper doesn't put node on PATH, so it has to come from here.
    nodejs
    codex
    (callPackage ./pkgs/ant.nix { }) # Claude API from the terminal
  ];
}
