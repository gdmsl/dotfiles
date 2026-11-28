# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  libreoffice.nix — LibreOffice, OnlyOffice and the TexMaths extension       ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# TexMaths embeds LaTeX equations as images in LibreOffice documents. It isn't
# in nixpkgs, so this module fetches the .oxt and installs it.
#
# Extensions are registered with `unopkg`, which writes into
# ~/.config/libreoffice — mutable state Nix doesn't manage. So installing it
# needs an activation script rather than a package, and a marker file records
# which version is installed so the script only does work after a version bump.
#
# Two consequences of that: removing the extension through LibreOffice's own UI
# leaves the marker in place (delete the marker to force a reinstall), and the
# first run on a new home directory takes a few seconds while LibreOffice
# starts a JVM.

{ config, pkgs, lib, ... }:

let
  # https://extensions.libreoffice.org/en/extensions/show/9215
  # To bump: change the version, then `nix-prefetch-url <url>` for the hash.
  texmathsOxt = pkgs.fetchurl {
    url = "https://downloads.sourceforge.net/project/texmaths/0.52.6/TexMaths-0.52.6.oxt";
    sha256 = "1gmrxj7frchccwlb6d72j2ln243309pvymm320hh9akwn4wmam64";
  };

  # Records which .oxt is installed. ~/.local/state is where state that's
  # neither config nor cache belongs.
  stateFile = "${config.xdg.stateHome}/texmaths/installed-oxt";

  # OnlyOffice settings we pin. The rest of the file is OnlyOffice's own
  # runtime state (window positions, recent folders, printer), so it stays
  # mutable and out of the repo; only these keys are rewritten on activation.
  onlyofficeConf = "${config.xdg.configHome}/onlyoffice/DesktopEditors.conf";
  onlyofficeSettings = {
    # Without this, OnlyOffice draws its own title bar inside a transparent
    # shadow margin, and niri's focus ring fills that margin as a thick band.
    # niri draws no title bar for X11 windows, so the window simply has none.
    titlebar = "system";
  };
in
{
  home.packages = with pkgs; [
    # Upstream retired the fresh/still release split, so nixpkgs collapsed both
    # into one `libreoffice-stable`. This is the GTK build, matching gtk.nix;
    # `libreoffice-qt-stable` is the Qt one.
    libreoffice-stable
    # Reads and writes .docx/.xlsx/.pptx natively instead of converting via
    # ODF, so layout survives a round trip better. Worth having when a file has
    # to go back to someone on Microsoft Office.
    onlyoffice-desktopeditors
    # LaTeX engine, the usual maths packages, and the DVI-to-image converters
    # TexMaths calls. ~750 MB; texliveSmall is enough for basic equations.
    texliveMedium
    ghostscript
  ];

  # entryAfter "writeBoundary" runs this once Home Manager has finished linking
  # dotfiles, so unopkg's writes can't collide with that.
  home.activation.installTexMaths =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      installed_marker="${stateFile}"
      desired="${texmathsOxt}"

      # Only act when the installed version differs from the wanted one.
      #
      # Every activation step is concatenated into one bash script, so `exit`
      # here would abandon the rest of activation. Same goes for any command
      # that fails — see the guards below.
      if [ ! -e "$installed_marker" ] || [ "$(cat "$installed_marker" 2>/dev/null)" != "$desired" ]; then
        # DRY_RUN_CMD is empty normally and `:` under `home-manager -n`, so
        # only do real work when it's empty — that keeps the marker honest.
        if [ -z "$DRY_RUN_CMD" ]; then
          # unopkg needs /run/user/$UID, which logind only creates once you
          # log in. Activation also runs at boot, before any session exists,
          # and unopkg then fails with "cannot create directory
          # '/run/user/1000'". Left unguarded that failure aborts activation,
          # taking the ~/.config symlinks with it — so skip when the directory
          # isn't there, and treat unopkg failing as non-fatal.
          if [ ! -d "/run/user/$(${pkgs.coreutils}/bin/id -u)" ]; then
            echo "TexMaths: no XDG_RUNTIME_DIR yet (boot-time activation) — deferring."
          else
            mkdir -p "$(dirname "$installed_marker")"
            # -f replaces an existing copy, which is how version bumps apply.
            # --suppress-license accepts the licence prompt without asking.
            if ${pkgs.libreoffice-stable}/bin/unopkg add \
                 --suppress-license -f "$desired"; then
              echo "$desired" > "$installed_marker"
            else
              # Marker untouched, so the next activation tries again.
              echo "TexMaths: unopkg failed — continuing activation anyway." >&2
            fi
          fi
        else
          echo "Would install TexMaths from $desired"
        fi
      fi
    '';

  # Sets each key in onlyofficeSettings in the [General] section of
  # DesktopEditors.conf, adding the key, section or file when missing.
  home.activation.onlyofficeSettings =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      conf="${onlyofficeConf}"
      # OnlyOffice writes the whole file back when it quits, which would undo
      # the edit, so leave it alone while it runs; the next activation applies it.
      if ${pkgs.procps}/bin/pgrep -u "$USER" -x DesktopEditors >/dev/null; then
        echo "OnlyOffice is running; its settings apply on the next activation."
      elif [ -n "$DRY_RUN_CMD" ]; then
        echo "Would set OnlyOffice settings in $conf"
      else
        mkdir -p "$(dirname "$conf")"
        [ -e "$conf" ] || printf '[General]\n' > "$conf"
        grep -qx '\[General\]' "$conf" || printf '\n[General]\n' >> "$conf"
        ${lib.concatStrings (lib.mapAttrsToList (key: value: ''
          if grep -q '^${key}=' "$conf"; then
            sed -i 's|^${key}=.*|${key}=${value}|' "$conf"
          else
            sed -i '/^\[General\]$/a ${key}=${value}' "$conf"
          fi
        '') onlyofficeSettings)}
      fi
    '';
}
