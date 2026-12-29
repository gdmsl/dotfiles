# Element (Matrix), pointed at the real keyring.
#
# Electron picks where to encrypt its secrets from XDG_CURRENT_DESKTOP, and
# `niri` matches nothing it knows, so it falls back to a hardcoded key. Element
# refuses to run that way and reports "Your system has an unsupported keyring",
# although gnome-keyring is running.
#
# The --password-store flag overrides the guess. It has to be in the wrapper:
# ~/.config/electron-flags.conf is a convention of other distros' launcher
# scripts, which nixpkgs' wrapper doesn't read.

{ pkgs, ... }:

let
  # symlinkJoin rather than overrideAttrs, which would rebuild Element from
  # source. The shipped desktop entry says `Exec=element-desktop` with no path,
  # so launchers get this wrapper too.
  element = pkgs.symlinkJoin {
    name = "element-desktop-${pkgs.element-desktop.version}";
    paths = [ pkgs.element-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/element-desktop \
        --add-flags "--password-store=gnome-libsecret"
    '';
  };
in
{
  home.packages = [ element ];
}
