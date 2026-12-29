# nixpkgs config for the NixOS hosts (default.nix) and the standalone Home
# Manager profiles (flake.nix), which don't see the NixOS one.
lib:

{
  # Matches the derivation name, which isn't always the attribute you
  # installed: `nix eval nixpkgs#foo.name` tells you what to write.
  allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "acli"
      "acli-unwrapped"
      "antigravity-cli"
      "aptos-fonts"
      "aptos-fonts.zip" # the requireFile src derivation inherits the unfree license too
      "claude-code"
      "corefonts"
      "cups-toshiba-estudio-mono" # system/toshiba-mono.nix
      "discord"
      "discord-unwrapped" # discord is a wrapper; the inner drv is evaluated too
      "logseq"
      "microsoft-edge"
      "slack"
      "spotify"
      "ventoy-gtk3" # the GTK variant renames the derivation from `ventoy`
      "vista-fonts"
      "zoom"
    ];

  # These include the version, so a package bump breaks the entry and the build
  # tells you to update it.
  permittedInsecurePackages = [
    "electron-39.8.10" # end-of-life, bundled by Logseq
    "ventoy-gtk3-1.1.18" # prebuilt binaries nixpkgs can't audit (nixpkgs#404663)
  ];
}
