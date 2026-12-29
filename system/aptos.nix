# Aptos — Microsoft's default Office font (since 2023).
#
# Not in nixpkgs: Microsoft's licence forbids redistribution, so there's no URL
# to fetch. `requireFile` covers this case — you supply the file yourself and
# Nix identifies it by hash rather than by path.
#
# That indirection is also necessary because the zip sits in third-party/, which
# is gitignored, and flakes only see git-tracked files.
#
# Once per machine:
#
#   third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip
#
# After that, `sudo nixos-rebuild switch` builds normally. If you ever
# garbage-collect the store object, just run it again.

{
  stdenvNoCC,
  lib,
  requireFile,
  unzip,
}:

stdenvNoCC.mkDerivation {
  pname = "aptos-fonts";
  version = "2024-05-29";

  src = requireFile {
    name = "aptos-fonts.zip";
    sha256 = "6528fd120e719a9f985e94214eca6887d1653b88456916a792a630b02e95b025";
    message = ''
      Aptos.zip is not in the Nix store yet. Run this from the dotfiles
      repo root, then retry the rebuild:

        third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip

      If you don't have the zip yet, see third-party/README.md for the
      download link.
    '';
  };

  nativeBuildInputs = [ unzip ];

  # The Aptos zip extracts flat (no top-level directory), which trips up
  # stdenv's default unpack phase ("unpacker appears to have produced no
  # directories"). Skip it and unpack manually in installPhase instead.
  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    unzip $src
    install -Dm644 -t $out/share/fonts/truetype *.ttf
    runHook postInstall
  '';

  meta = with lib; {
    description = "Aptos — Microsoft's default Office sans-serif typeface";
    homepage = "https://learn.microsoft.com/en-us/typography/font-list/aptos";
    # Licensed through Microsoft 365. Don't redistribute the zip.
    license = licenses.unfree;
    platforms = platforms.all;
  };
}
