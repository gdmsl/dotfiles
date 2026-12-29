# Neovide, a GUI for Neovim. Only window and process settings live here; its
# vim.g.neovide_* variables are in neovim.nix.
# https://neovide.dev/config-file.html

{ config, ... }:

{
  programs.neovide = {
    enable = true;

    settings = {
      # A compositor-spawned app may not have the login shell's PATH, so point
      # at the nvf-wrapped nvim from neovim.nix.
      neovim-bin = "${config.programs.nvf.finalPackage}/bin/nvim";

      fork = true; # return the prompt at once

      frame = "full";
      theme = "auto"; # follow system light/dark
      vsync = true;

      # Same fonts as kitty.nix
      font = {
        normal = [ "FiraCode Nerd Font Mono" ];
        italic = [ "Maple Mono NF" ];
        bold_italic = [ "Maple Mono NF" ];
        size = 12.0;
      };
    };
  };
}
