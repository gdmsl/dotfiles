# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  vicinae.nix — Vicinae application launcher                                ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Application launcher, from its own flake rather than nixpkgs. Runs as a
# daemon so the window opens instantly.

{ inputs, pkgs, ... }:

{
  imports = [
    inputs.vicinae.homeManagerModules.default
  ];

  # Upstream hardcodes gcc15Stdenv, but numen (its calculator lib) builds with
  # our default stdenv, and linking fails on the libstdc++ mismatch. Build
  # vicinae with the same stdenv.
  programs.vicinae.package =
    inputs.vicinae.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      gcc15Stdenv = pkgs.stdenv;
    };

  programs.vicinae = {
    enable = true;
    # Runs as a daemon so the window opens instantly.
    systemd.enable = true;
    # Layered over ~/.config/vicinae/settings.json, which stays writable for
    # the GUI; values set here win.
    settings = {
      # File search is unused, and its indexer crawls all of $HOME in the
      # background, keeping a CPU core busy and draining the battery.
      providers.files.preferences.autoIndexing = false;
    };
  };
}
