# Default applications and standard user directories. The values in mimeApps are
# .desktop file names; list the installed ones with
#   ls /etc/profiles/per-user/$USER/share/applications

{
  config,
  pkgs,
  lib,
  ...
}:

{
  xdg = {
    enable = true;

    # ── XDG user directories ──────────────────────────────────────────────
    # createDirectories is OFF on purpose: it would `mkdir` every path at
    # activation, including the vault ones. If the vault were locked during a
    # rebuild, that would create Documents/Pictures inside the bare mountpoint
    # and shadow the real data once unlocked. We scaffold the dirs ourselves
    # below, guarding the vault paths behind a mount check.
    userDirs = {
      enable = true;
      createDirectories = false;
      setSessionVariables = true;
      desktop = "${config.home.homeDirectory}/Desktop";
      documents = "${config.home.homeDirectory}/Personal/Documents";
      download = "${config.home.homeDirectory}/Downloads";
      music = "${config.home.homeDirectory}/Music";
      pictures = "${config.home.homeDirectory}/Personal/Pictures";
      videos = "${config.home.homeDirectory}/Videos";
      templates = "${config.home.homeDirectory}/Templates";
      publicShare = "${config.home.homeDirectory}/Public";
      # Home Manager defaults XDG_PROJECTS_DIR to ~/Projects; use the
      # OneDrive-synced work tree.
      extraConfig.PROJECTS = "${config.home.homeDirectory}/QPerfect/Projects";
    };

    mimeApps = {
      enable = true;
      defaultApplications = {
        # ── Web browser ───────────────────────────────────────────────
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
        "x-scheme-handler/chrome" = "firefox.desktop";
        "text/html" = "firefox.desktop";
        "application/x-extension-htm" = "firefox.desktop";
        "application/x-extension-html" = "firefox.desktop";
        "application/x-extension-shtml" = "firefox.desktop";
        "application/xhtml+xml" = "firefox.desktop";
        "application/x-extension-xhtml" = "firefox.desktop";
        "application/x-extension-xht" = "firefox.desktop";

        # ── Image viewer (Loupe / GNOME Image Viewer) ────────────────
        "image/jpeg" = "org.gnome.Loupe.desktop";
        "image/bmp" = "org.gnome.Loupe.desktop";
        "image/gif" = "org.gnome.Loupe.desktop";
        "image/jpg" = "org.gnome.Loupe.desktop";
        "image/pjpeg" = "org.gnome.Loupe.desktop";
        "image/png" = "org.gnome.Loupe.desktop";
        "image/tiff" = "org.gnome.Loupe.desktop";
        "image/webp" = "org.gnome.Loupe.desktop";
        "image/x-bmp" = "org.gnome.Loupe.desktop";
        "image/x-gray" = "org.gnome.Loupe.desktop";
        "image/x-icb" = "org.gnome.Loupe.desktop";
        "image/x-ico" = "org.gnome.Loupe.desktop";
        "image/x-png" = "org.gnome.Loupe.desktop";
        "image/x-portable-anymap" = "org.gnome.Loupe.desktop";
        "image/x-portable-bitmap" = "org.gnome.Loupe.desktop";
        "image/x-portable-graymap" = "org.gnome.Loupe.desktop";
        "image/x-portable-pixmap" = "org.gnome.Loupe.desktop";
        "image/x-xbitmap" = "org.gnome.Loupe.desktop";
        "image/x-xpixmap" = "org.gnome.Loupe.desktop";
        "image/x-pcx" = "org.gnome.Loupe.desktop";
        "image/svg+xml" = "org.gnome.Loupe.desktop";
        "image/svg+xml-compressed" = "org.gnome.Loupe.desktop";
        "image/vnd.wap.wbmp" = "org.gnome.Loupe.desktop";
        "image/x-icns" = "org.gnome.Loupe.desktop";

        # ── Text and source code (Neovide) ────────────────────────────
        # All of these inherit from text/plain, but not every launcher follows
        # that. `xdg-mime query filetype <file>` prints a file's type.
        "text/plain" = "neovide.desktop"; # .txt, and anything unrecognised but textual
        "text/julia" = "neovide.desktop"; # .jl
        "text/x-python" = "neovide.desktop"; # .py
        "text/x-csrc" = "neovide.desktop"; # .c
        "text/x-chdr" = "neovide.desktop"; # .h
        "text/x-c++src" = "neovide.desktop"; # .cpp, .cxx, .cc, .c++
        "text/x-c++hdr" = "neovide.desktop"; # .hpp, .hxx, .hh

        # ── Documents, files, schemes ─────────────────────────────────
        "application/pdf" = "org.pwmt.zathura.desktop";
        "text/markdown" = "inlyne.desktop"; # view; edit .md with Neovide via "Open With"
        "x-scheme-handler/mailto" = "chromium.desktop";
        "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
        "inode/directory" = "dev.noctalia.luciole.desktop";

        # ── LibreOffice (documents, presentations, spreadsheets) ──────
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" =
          "libreoffice-writer.desktop";
        "application/msword" = "libreoffice-writer.desktop";
        "application/rtf" = "libreoffice-writer.desktop";
        "application/vnd.oasis.opendocument.text" = "libreoffice-writer.desktop";
        "application/vnd.openxmlformats-officedocument.presentationml.presentation" =
          "libreoffice-impress.desktop";
        "application/vnd.ms-powerpoint" = "libreoffice-impress.desktop";
        "application/vnd.oasis.opendocument.presentation" = "libreoffice-impress.desktop";
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "libreoffice-calc.desktop";
        "application/vnd.ms-excel" = "libreoffice-calc.desktop";
        "application/vnd.oasis.opendocument.spreadsheet" = "libreoffice-calc.desktop";

        # ── Messaging ─────────────────────────────────────────────────
        "x-scheme-handler/sgnl" = "signal.desktop";
        "x-scheme-handler/signalcaptcha" = "signal.desktop";
      };
    };
  };

  # ── Raw config files ────────────────────────────────────────────────────
  xdg.configFile = {
    "fastfetch/config.jsonc".source = ../raw/fastfetch/config.jsonc;
    "tofi/cheatsheet".source = ../raw/tofi/cheatsheet;
    "fuzzel/prompt.ini".source = ../raw/fuzzel/prompt.ini;
    "mpv/mpv.conf".source = ../raw/mpv/mpv.conf;
    "mpv/input.conf".source = ../raw/mpv/input.conf;
    "gdb/gdbinit".source = ../raw/gdb/gdbinit;
  };

  # ── Scaffold the XDG user directories ─────────────────────────────────────
  # createDirectories is off, see above. `run` honours dry runs.
  home.activation.scaffoldUserDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/Desktop" "$HOME/Public"
    if ${pkgs.util-linux}/bin/mountpoint -q "$HOME/Personal"; then
      run mkdir -p "$HOME/Personal/Documents" "$HOME/Personal/Pictures"
    fi
  '';
}
