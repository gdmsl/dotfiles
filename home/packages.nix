# Desktop packages, on top of the ones in common.nix.

{ pkgs, inputs, ... }:

let
  bimbumbam = inputs.bimbumbam.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # Pinned to an older nixpkgs (the nixpkgs-logseq input): on current nixpkgs
  # it isn't cached and building from source hangs. Reusing `pkgs.config` keeps
  # the unfree and insecure allowances from applying. This shadows pkgs.logseq
  # for the plain `logseq` in the list below.
  #
  # The system mesa in /run/opengl-driver needs a newer glibc than this
  # logseq's, so it fails to load. The wrapper points GBM/EGL/DRI at the mesa
  # from the same pinned nixpkgs instead, and drops the session LD_LIBRARY_PATH
  # (alsa-lib, sane) for the same reason.
  logseqPkgs = import inputs.nixpkgs-logseq {
    inherit (pkgs) config;
    inherit (pkgs.stdenv.hostPlatform) system;
  };
  logseq = pkgs.symlinkJoin {
    name = "logseq-wrapped";
    paths = [ logseqPkgs.logseq ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = with logseqPkgs; ''
      wrapProgram $out/bin/logseq \
        --unset LD_LIBRARY_PATH \
        --set GBM_BACKENDS_PATH ${mesa}/lib/gbm \
        --set LIBGL_DRIVERS_PATH ${mesa}/lib/dri \
        --set __EGL_VENDOR_LIBRARY_FILENAMES ${mesa}/share/glvnd/egl_vendor.d/50_mesa.json
    '';
  };

  # ventoy-gui elevates with pkexec, but xwayland-satellite only admits the
  # session user, so root's window is refused. The wrapper lets root onto the
  # display while Ventoy runs and revokes it on exit.
  ventoy-full-gtk = pkgs.symlinkJoin {
    name = "ventoy-gui-xhost";
    paths = [ pkgs.ventoy-full-gtk ];
    postBuild = ''
      rm $out/bin/ventoy-gui
      cat > $out/bin/ventoy-gui <<EOF
      #!${pkgs.runtimeShell}
      ${pkgs.xhost}/bin/xhost +si:localuser:root >/dev/null
      trap '${pkgs.xhost}/bin/xhost -si:localuser:root >/dev/null' EXIT
      ${pkgs.ventoy-full-gtk}/bin/ventoy-gui "\$@"
      EOF
      chmod +x $out/bin/ventoy-gui
    '';
  };

  # Pinned the same way (the nixpkgs-zotero input): on current nixpkgs the
  # zotero build fails against firefox-esr 153.4. Shadows pkgs.zotero below.
  zotero =
    (import inputs.nixpkgs-zotero {
      inherit (pkgs) config;
      inherit (pkgs.stdenv.hostPlatform) system;
    }).zotero;

  # hid-parser 0.1.0 pins its build backend to flit_core <4, but nixpkgs now
  # ships flit_core 4, so the build fails. The pin is only a version cap, so
  # relaxing it is safe.
  # shortcut: drop once nixpkgs fixes hid-parser upstream.
  solaar = pkgs.solaar.override {
    python3Packages = pkgs.python3Packages.overrideScope (
      _: prev: {
        hid-parser = prev.hid-parser.overridePythonAttrs (old: {
          postPatch = (old.postPatch or "") + ''
            substituteInPlace pyproject.toml \
              --replace-fail "flit_core >=3.2,<4" "flit_core >=3.2"
          '';
        });
      }
    );
  };
in
{
  # kitty, kanshi, and the icon, cursor and Qt themes come from their modules
  # in terminal/ and desktop/.
  home.packages = with pkgs; [
    # ── CLI and media ─────────────────────────────────────────────────────
    btop # resource monitor
    # Single-screen system overview (also has a web mode). Its REST API tests
    # need a local server the build sandbox can't reach, so they fail.
    (glances.overridePythonAttrs { doCheck = false; })
    ffmpeg
    exiftool # read/write media metadata
    sox # `rec -V out.wav` records the mic with a live level meter
    psmisc # killall, pstree, fuser
    # lspci, lsusb and lshw are in system/default.nix, so root has them too.
    nvtop # GPU monitor

    # ── Wayland / Desktop utilities ───────────────────────────────────────
    wl-clipboard # wl-copy / wl-paste
    tofi # menu (like dmenu)
    fuzzel # menu; used for text prompts, where pasting works
    uni # unicode database, for unicode-symbols
    brightnessctl # backlight control
    playerctl # MPRIS media player control (play/pause/next)
    grim # screenshots
    slurp # region selector
    hyprlock # screen locker, launched by hypridle
    hypridle # idle daemon
    udiskie # auto-mount removable drives
    xwayland-satellite # X11 compatibility for niri (Zoom, Qt5/xcb apps)
    gvfs
    # virtual filesystem (trash, MTP, etc.). Ships its own
    # systemd user unit and D-Bus activation files, so the
    # daemon comes up without services.gvfs.enable.
    libnotify # notify-send
    networkmanagerapplet # Wi-Fi tray icon
    pavucontrol # PulseAudio/PipeWire volume control GUI
    solaar # pair/manage Logitech Unifying receivers

    # ── Browsers ──────────────────────────────────────────────────────────
    firefox
    chromium

    # ── Applications ──────────────────────────────────────────────────────
    bimbumbam # fullscreen Wayland keyboard-basher (toddler-proof mode)
    mpv # media player
    nautilus
    # GNOME file manager; kept as the fallback, and what
    # GTK apps' own "open containing folder" tends to reach for
    gnome-text-editor
    file-roller # GUI archive manager (zip, tar, 7z, … — browse/extract)
    zathura # minimal PDF/ebook viewer (vim keybindings)
    inlyne # Markdown viewer (GPU-rendered, live reload)
    evince # GNOME PDF viewer
    simple-scan # "Document Scanner": scan to PDF/PNG, multi-page
    xournalpp # handwritten notes / PDF annotation (stylus-friendly)
    loupe # GNOME image viewer
    satty # screenshot annotation tool
    zotero # reference manager
    keepassxc # offline password manager (KDBX database files)
    hyprpicker # color picker
    wf-recorder # screen recorder
    gpu-screen-recorder # used by Noctalia's screen-recorder plugin
    obs-studio
    inkscape # vector graphics editor
    gimp # image editor
    darktable # photo editing / RAW processing

    # ── Typing games ──────────────────────────────────────────────────────
    ttyper # terminal typing test (monkeytype-style)
    thokr # typing TUI with result graphs and history
    typespeed # curses game: type the words before they cross the screen
    gtypist # terminal typing tutor with lessons

    # Multiboot USB creator: write the drive once, then copy ISOs onto it.
    # Run `ventoy-gui` (desktop entry "Ventoy").
    #
    # The -full-gtk variant is the one worth having — plain `ventoy` builds with
    # no GUI and no ext4/NTFS/XFS/LUKS support. Note the derivation is called
    # `ventoy-gtk3`, which is the name that has to appear in the unfree and
    # insecure lists in system/nixpkgs-config.nix.
    ventoy-full-gtk

    # ── Communication / productivity ──────────────────────────────────────
    discord
    # Element (Matrix) is in element.nix — it needs a wrapper to find the keyring.
    signal-desktop
    slack
    telegram-desktop
    zoom-us
    microsoft-edge
    spotify
    logseq

    # Desktop-only, unlike the agents in ai.nix: its prebuilt binary needs the
    # PCLMUL CPU instruction, which some servers lack, and then the build fails.
    antigravity-cli # Google's agent CLI (the `agy` command)

    # ── GNOME keyring / secrets ───────────────────────────────────────────
    gnome-keyring # secrets daemon
    seahorse # GUI for managing keyring secrets

    # ── Fonts ─────────────────────────────────────────────────────────────
    # System-wide ones are in system/default.nix.
    maple-mono.NF # Maple Mono with Nerd Font glyphs
    nerd-fonts.fira-code # FiraCode with Nerd Font glyphs
    nerd-fonts.symbols-only # just the icon glyphs (for symbol_map fallback)
    inter # clean sans-serif (UI font)
    carlito # metric-compatible Calibri replacement
    corefonts # Microsoft core fonts (Times, Arial, etc.)
    vista-fonts # Consolas, Cambria, etc.

    # ── Theming ───────────────────────────────────────────────────────────
    # Colloid-Dark inherits from breeze, so without this every icon it doesn't
    # have triggers a full-theme scan.
    kdePackages.breeze-icons
    # Plenty of GTK and Qt apps ask for Adwaita icons by name when their own
    # theme is missing one, even though Colloid doesn't inherit from it.
    adwaita-icon-theme
    nwg-look # GTK theme settings GUI for Wayland
    dconf # GNOME settings backend (needed for GTK config)
  ];
}
