# Profile for machines you only SSH into: common.nix without a compositor or
# GUI apps. On a fresh box with Nix but no home-manager:
#
#   nix run github:nix-community/home-manager -- switch \
#       --flake github:gdmsl/dotfiles#gdmsl-tty

{ pkgs, ... }:

{
  imports = [ ./common.nix ];

  # rbw.nix picks a Qt dialog; ask in the terminal instead.
  programs.rbw.settings.pinentry = pkgs.pinentry-curses;

  # The desktop gets these from system/default.nix. No nvtop, since the GPU
  # vendor is unknown.
  home.packages = with pkgs; [
    lshw
    pciutils # lspci
    usbutils # lsusb
  ];
}
