# Desktop profile. Rebuild after editing anything under home/:
#   sudo nixos-rebuild switch --flake .#yara

{ config, lib, ... }:

let
  # A plain symlink into the vault instead of a store copy, so the app's data
  # stays encrypted.
  link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Personal/${path}";
in
{
  imports = [
    ./common.nix # shared with the headless profile
    ./packages.nix
    ./antigravity.nix # agy, antigravity-personal
    ./ssh.nix
    ./terminal/kitty.nix
    ./editor/neovide.nix
    ./desktop/hyprland.nix
    ./desktop/niri.nix
    ./desktop/portal.nix # portal backends (screen sharing)
    ./desktop/gtk.nix # GTK theme, icons, cursor
    ./desktop/qt.nix # Qt theme (qt6ct + Kvantum), matched to GTK
    ./desktop/luciole.nix # file manager
    ./desktop/kanshi.nix # display profiles
    ./desktop/noctalia.nix # desktop shell
    ./desktop/vicinae.nix # launcher
    ./desktop/anyrun.nix # launcher
    ./firefox.nix # launcher for the personal profile
    ./element.nix # Element with the right keyring backend
    ./libreoffice.nix # LibreOffice, OnlyOffice, TexMaths
    ./prismlauncher.nix # Minecraft launcher
    ./services.nix # systemd user services
    ./xdg.nix # MIME types and default apps
    ./scripts.nix # scripts in ~/.local/bin
    ./hub.nix # terminal homepage
  ];

  # Added to the ones in common.nix.
  home.sessionVariables = {
    BROWSER = "firefox";
    TERMINAL = "kitty";
    SAL_DISABLE_OPENCL = "1"; # LibreOffice's OpenCL rendering is buggy
    MOZ_WEBRENDER = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  home.sessionPath = [ "/var/lib/flatpak/exports/bin" ];

  # Store copies: edits to raw/ need a rebuild to take effect.
  xdg.configFile = {
    "fontconfig/fonts.conf".source = ../raw/fontconfig/fonts.conf;
    "paru/paru.conf".source = ../raw/paru/paru.conf;
    # Chrome and Edge read the same flags as Chromium, each from its own file.
    "chromium-flags.conf".source = ../raw/chromium-flags.conf;
    "chrome-flags.conf".source = ../raw/chromium-flags.conf;
    "microsoft-edge-flags.conf".source = ../raw/chromium-flags.conf;
    "electron-flags.conf".source = ../raw/electron-flags.conf;
    "locale.conf".source = ../raw/locale.conf;
    "onedrive/config".source = ../raw/onedrive/config;
  };

  home.file = {
    ".latexmkrc".source = ../raw/latexmkrc;
    ".screenrc".source = ../raw/screenrc;
    ".ticker.yaml".source = ../raw/ticker.yaml;
    ".makepkg.conf".source = ../raw/makepkg.conf;

    ".local/share/TelegramDesktop".source = link ".local/share/TelegramDesktop";
    ".config/discord".source = link ".config/discord";
  }
  # The ssh-agent only loads keys it finds in ~/.ssh.
  //
    lib.genAttrs
      [
        ".ssh/id_rsa"
        ".ssh/id_rsa.pub"
        ".ssh/id_mldsa44_ed25519"
        ".ssh/id_mldsa44_ed25519.pub"
        ".ssh/id_rsa.forstrasbourgsake"
        ".ssh/id_rsa.forstrasbourgsake.pub"
      ]
      (path: {
        source = link path;
      });
}
